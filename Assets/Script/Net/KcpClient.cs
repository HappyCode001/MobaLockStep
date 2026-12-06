// 职责：KCP 客户端：连接/收发/重连/追帧请求/裸 UDP RTT/延迟显示
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去掉反编译的多余强转与冗余局部变量、统一用 RawPingByte 常量、
//          删掉没人用的 recivedMessage/kcpClient/ReceiveAsync、给公开成员补注释
using System;
using System.Buffers;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using System.Net.Sockets.Kcp;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Google.Protobuf;
using UnityEngine;
using Debug = UnityEngine.Debug;

public class KcpClient : MonoBehaviour, IKcpCallback
{
	/// <summary>单例（Awake 赋值；GameManeger / 输入 / 收包分发都从这里取，实例字段可能比它晚可用）</summary>
	public static KcpClient Instance;

	/// <summary>Inspector 配置：本端 id，同时决定 KCP 握手 conv、上行 Player、服务端 PlayerID</summary>
	public uint conv;

	/// <summary>连接目标端口固定 9000，地址由 IsLocal / IP 决定</summary>
	public string IP;

	/// <summary>勾上直接连本机固定地址（旧调试用）</summary>
	public bool IsLocal = false;

	public UdpClient client;

	// ★ [恢复] 实际类型是 SimpleSegManager.Kcp（IL 实证），ILSpy 丢了类型限定
	public SimpleSegManager.Kcp kcp;

	public IPEndPoint EndPoint;

	public CancellationTokenSource Token = new CancellationTokenSource();

	/// <summary>多久收不到任何 UDP 包就判定断线重连</summary>
	public float ReconnectTimeout = 3f;

	private float lastRecvTime;

	private bool reconnecting;

	/// <summary>本地已应用到的逻辑帧（int.MinValue = 处于第 0 帧初始状态，等服务器补帧）</summary>
	public int LastFrame = int.MinValue;

	/// <summary>true = 正在回放追帧批次（这期间的帧不计「操作延迟」、也不上报校验/快照）</summary>
	public bool Replaying;

	private float lastReplayRequest = -10f;

	/// <summary>裸 UDP ping 的 RTT（毫秒，EMA 0.5；&lt; 0 表示还没测到）</summary>
	public float RttMs = -1f;

	private const byte RawPingByte = 9;

	private static readonly byte[] RawPingPacket = { RawPingByte };

	/// <summary>追帧请求的最小间隔，避免每帧都发（force 可绕过）</summary>
	private const float ReplayRequestInterval = 0.5f;

	/// <summary>裸 ping 间隔</summary>
	private const float PingInterval = 1f;

	private float lastPingTime;

	public static readonly Stopwatch Clock = Stopwatch.StartNew();

	private long rawPingSentTicks;

	/// <summary>网络轮询周期（毫秒）：Windows 提升计时器粒度后 2ms 才有意义，见 AGENTS 坑 15</summary>
	private const int NetPollMs = 2;

	private int reconnectCount;

	private ResolvingPakege resolving;

	/// <summary>
	/// 收包分发器（懒取单例）。
	/// ★ [修复] 原来在 Awake 里一次性缓存 ResolvingPakege.Instant：两个组件都挂在 NetObject 上且
	/// KcpClient 排在前面，KcpClient.Awake 先跑，此时 ResolvingPakege.Instant 还是 null，
	/// 缓存值就永远是 null —— 收包循环把每个包都丢进 `resolving?.MesEnqueue` 的空引用，
	/// 表现是“连上了、心跳不断、但永远不会握手/初始化英雄”。改成用时再取。
	/// </summary>
	private ResolvingPakege Resolving
	{
		get
		{
			if (resolving == null)
			{
				resolving = ResolvingPakege.Instant;
			}
			return resolving;
		}
	}

	/// <summary>进程启动以来的毫秒数（唯一允许的时间源：Time.realtimeSinceStartup 会被帧量化）</summary>
	public static double NowMs => Clock.Elapsed.TotalMilliseconds;

	public bool IsReconnecting => reconnecting;

	private bool NetBlocked => GameManeger.Instance != null && GameManeger.Instance.SimulateDisconnect;

	private void Awake()
	{
		Instance = this;
		EnableTimerResolution();
		client = new UdpClient(0);
		kcp = new SimpleSegManager.Kcp(conv, this, null);
		kcp.NoDelay(1, 10, 2, 1);
		EndPoint = new IPEndPoint(IPAddress.Parse(IsLocal ? "192.168.2.3" : IP), 9000);
		lastRecvTime = Time.realtimeSinceStartup;
	}

	private void Start()
	{
		// ★ [修复] Start 一定在所有 Awake 之后：这里再确认一次分发器是否可用，缺组件就别静默丢包
		if (Resolving == null)
		{
			LogTags.ConfigError("场景里找不到 ResolvingPakege，收到的报文不会被处理（不会握手、不会初始化英雄）");
		}
		StartReciveClientUdpByte();
		LogTags.Connect($"连接中 → {EndPoint}（conv={conv}）");
		SendHello();
		Task.Run(async () =>
		{
			while (!Token.IsCancellationRequested)
			{
				DateTimeOffset utcNow = DateTimeOffset.UtcNow;
				kcp.Update(in utcNow);
				var (memoryOwner, length) = kcp.TryRecv();
				if (memoryOwner != null)
				{
					byte[] res = memoryOwner.Memory.Span.Slice(0, length).ToArray();
					memoryOwner.Dispose();
					Resolving?.MesEnqueue(res);
				}
				await Task.Delay(NetPollMs);
			}
		}, Token.Token);
	}

	private void Update()
	{
		if (reconnecting)
		{
			return;
		}
		if (Time.realtimeSinceStartup - lastPingTime >= PingInterval)
		{
			lastPingTime = Time.realtimeSinceStartup;
			SendRawPing();
		}
		if (Time.realtimeSinceStartup - lastRecvTime > ReconnectTimeout)
		{
			LogTags.Drop($"超时：{ReconnectTimeout:F1}s 未收到服务器数据（本地帧 {LastFrame}），判定断线");
			Reconnect();
		}
	}

	/// <summary>
	/// 请求服务器补帧（从本地 LastFrame 之后开始）。0.5s 内重复调用会被忽略，force 绕过节流（追帧连要时用）。
	/// 返回 true 表示这次真的发出去了。
	/// </summary>
	public bool RequestReplay(bool force = false)
	{
		if (Replaying)
		{
			return false;
		}
		if (!force && Time.realtimeSinceStartup - lastReplayRequest < ReplayRequestInterval)
		{
			return false;
		}
		lastReplayRequest = Time.realtimeSinceStartup;
		SendPacket(2, new ReplayRequest { FromFrame = LastFrame }.ToByteArray());
		LogTags.Replay($"请求追帧：本地帧 {LastFrame} → 服务器");
		return true;
	}

	/// <summary>断线重连：换源端口重建 KCP（conv 不变），服务器按 conv 摘掉旧会话并重发 PlayerList</summary>
	public async void Reconnect()
	{
		if (reconnecting)
		{
			return;
		}
		reconnecting = true;
		reconnectCount++;
		LogTags.Drop($"断线重连第 {reconnectCount} 次：重建 socket（源端口会变，conv 不变 = {conv}）");
		try
		{
			client.Dispose();
		}
		catch
		{
		}
		await Task.Delay(500);
		client = new UdpClient(0);
		kcp = new SimpleSegManager.Kcp(conv, this, null);
		kcp.NoDelay(1, 10, 2, 1);
		lastRecvTime = Time.realtimeSinceStartup;
		Resolving?.MesPackages.Clear();
		Replaying = false;
		StartReciveClientUdpByte();
		SendHello();
		reconnecting = false;
	}

	private void SendHello()
	{
		SendPacket(0, Encoding.UTF8.GetBytes("Hello, KCP Server!"));
	}

	/// <summary>上报状态校验和（客户端每 5 帧一次）</summary>
	public void SendSyncCheck(int frame, int hash)
	{
		SendPacket(5, new SyncCheck { Frame = frame, Hash = hash }.ToByteArray());
	}

	/// <summary>上传关键帧快照（客户端每 75 帧一次，供对端追帧）</summary>
	public void SendStateSnapshot(int frame)
	{
		SendPacket(6, GameManeger.Instance.CaptureSnapshot(frame).ToByteArray());
	}

	/// <summary>统一封包：4 字节小端 mesType + protobuf body</summary>
	private void SendPacket(int mesType, byte[] body)
	{
		byte[] packet = new byte[4 + body.Length];
		BitConverter.GetBytes(mesType).CopyTo(packet, 0);
		body.CopyTo(packet, 4);
		SendAsync(packet, packet.Length);
	}

	private void SendRawPing()
	{
		if (NetBlocked)
		{
			return;
		}
		Interlocked.Exchange(ref rawPingSentTicks, Clock.ElapsedTicks);
		try
		{
			client.Send(RawPingPacket, RawPingPacket.Length, EndPoint);
		}
		catch
		{
		}
	}

	/// <summary>收到裸 ping 回包（不走 KCP）：算 RTT 并做 EMA</summary>
	public void OnRawPong()
	{
		long sentTicks = Interlocked.Exchange(ref rawPingSentTicks, 0L);
		if (sentTicks == 0)
		{
			return;
		}
		float rttMs = (float)((double)(Clock.ElapsedTicks - sentTicks) * 1000.0 / (double)Stopwatch.Frequency);
		if (rttMs < 0f)
		{
			rttMs = 0f;
		}
		RttMs = ((RttMs < 0f) ? rttMs : (RttMs * 0.5f + rttMs * 0.5f));
	}

	/// <summary>KCP 要发包时回调：交给 UDP 发出去</summary>
	public void Output(IMemoryOwner<byte> buffer, int avalidLength)
	{
		if (NetBlocked)
		{
			buffer.Dispose();
			return;
		}
		byte[] datagram = buffer.Memory.Span.Slice(0, avalidLength).ToArray();
		buffer.Dispose();
		client.SendAsync(datagram, datagram.Length, EndPoint);
	}

	/// <summary>把整包塞进 KCP（真正发出要等 kcp.Update → Flush）</summary>
	public void SendAsync(byte[] datagram, int bytes)
	{
		if (!NetBlocked)
		{
			kcp.Send(datagram.AsSpan(0, bytes), null);
		}
	}

	/// <summary>UDP 收包循环（async 任务）：KCP 包喂给 kcp.Input，裸 ping 回包直接结算 RTT</summary>
	public async void StartReciveClientUdpByte()
	{
		while (true)
		{
			try
			{
				UdpReceiveResult udpReceiveResult = await client.ReceiveAsync();
				if (NetBlocked)
				{
					continue;
				}
				lastRecvTime = Time.realtimeSinceStartup;
				if (udpReceiveResult.Buffer.Length == 1 && udpReceiveResult.Buffer[0] == RawPingByte)
				{
					OnRawPong();
				}
				else
				{
					kcp.Input(udpReceiveResult.Buffer);
				}
			}
			catch (SocketException e) when (e.SocketErrorCode == SocketError.ConnectionReset
				|| e.SocketErrorCode == SocketError.ConnectionRefused
				|| e.SocketErrorCode == SocketError.NetworkReset)
			{
				// ★ [修复] Windows 的 UDP 特性：往「没人监听的端口」发包会回 ICMP 端口不可达，
				// 下一次 ReceiveAsync 就抛 10054「远程主机强迫关闭了一个现有的连接」。
				// 原来这里 break，收包循环直接死掉 —— 服务器一旦重启/没开，客户端就永久收不到包
				//（2026-12-01 实测：服务端没起来时刷屏 10054，之后连重连都收不到回包）。
				// 这不是致命错误，丢掉这个异常继续收即可。
				continue;
			}
			catch (Exception e)
			{
				// 重连时会主动 Dispose 掉旧 socket，这种退出是预期行为，不用吓人
				if (!reconnecting)
				{
					LogTags.Error($"收包循环退出: {e.Message}");
				}
				break;
			}
		}
	}

	/// <summary>销毁前收尾（归还 Windows 计时器粒度、停掉轮询任务）</summary>
	public void DIspose()
	{
		Token.Cancel();
		DisableTimerResolution();
	}

	[DllImport("winmm.dll", EntryPoint = "timeBeginPeriod")]
	private static extern uint WinTimeBeginPeriod(uint period);

	[DllImport("winmm.dll", EntryPoint = "timeEndPeriod")]
	private static extern uint WinTimeEndPeriod(uint period);

	/// <summary>把系统计时器粒度提到 1ms（否则 Task.Delay(2) 实际 15.6ms）</summary>
	private static void EnableTimerResolution()
	{
		try
		{
			WinTimeBeginPeriod(1u);
		}
		catch
		{
		}
	}

	private static void DisableTimerResolution()
	{
		try
		{
			WinTimeEndPeriod(1u);
		}
		catch
		{
		}
	}
}
