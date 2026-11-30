using System;
using System.Buffers;
using System.Collections.Generic;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using System.Net.Sockets.Kcp;
using System.Net.Sockets.Kcp.Simple;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Google.Protobuf;
using UnityEngine;
using Object = UnityEngine.Object;
using Debug = UnityEngine.Debug;

public class KcpClient : MonoBehaviour, IKcpCallback
{
	public static KcpClient Instance;

	public SimpleKcpClient kcpClient;

	public string IP;

	public bool IsLocal = false;

	public Queue<byte[]> recivedMessage = new Queue<byte[]>();

	public UdpClient client;

	public uint conv;

	// ★ [恢复] 客户端实际引用的类型是 SimpleSegManager.Kcp（IL 实证），ILSpy 丢了类型限定
	public SimpleSegManager.Kcp kcp;

	public IPEndPoint EndPoint;

	public CancellationTokenSource Token = new CancellationTokenSource();

	public float ReconnectTimeout = 3f;

	private float lastRecvTime;

	private bool reconnecting;

	public int LastFrame = int.MinValue;

	public bool Replaying;

	private float lastReplayRequest = -10f;

	public float RttMs = -1f;

	private const byte RawPingByte = 9;

	private float lastPingTime;

	public static readonly Stopwatch Clock = Stopwatch.StartNew();

	private long rawPingSentTicks;

	private const int NetPollMs = 2;

	private int reconnectCount;

	private ResolvingPakege resolving;

	public static double NowMs => Clock.Elapsed.TotalMilliseconds;

	public bool IsReconnecting => reconnecting;

	private bool NetBlocked => (Object)(object)GameManeger.Instance != (Object)null && GameManeger.Instance.SimulateDisconnect;

	private void Awake()
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Expected Obj, but got Unknown
		Instance = this;
		EnableTimerResolution();
		resolving = ResolvingPakege.Instant;
		client = new UdpClient(0);
		kcp = new SimpleSegManager.Kcp(conv, (IKcpCallback)(object)this, (IRentable)null);
		((KcpCore<KcpSegment>)(object)kcp).NoDelay(1, 10, 2, 1);
		if (IsLocal)
		{
			EndPoint = new IPEndPoint(IPAddress.Parse("192.168.2.3"), 9000);
		}
		else
		{
			EndPoint = new IPEndPoint(IPAddress.Parse(IP), 9000);
		}
		lastRecvTime = Time.realtimeSinceStartup;
	}

	private void Start()
	{
		StartReciveClientUdpByte();
		Debug.Log((object)$"[状态] 连接中 → {EndPoint}（conv={conv}）");
		SendHello();
		Task.Run(async () =>
		{
			while (!Token.IsCancellationRequested)
			{
				SimpleSegManager.Kcp val = kcp;
				DateTimeOffset utcNow = DateTimeOffset.UtcNow;
				((KcpCore<KcpSegment>)(object)val).Update(in utcNow);
				var (memoryOwner, length) = ((Kcp<KcpSegment>)(object)kcp).TryRecv();
				if (memoryOwner != null)
				{
					// C# 9 的 async 方法里不能声明 Span 局部变量（ILSpy 拆出来的），合并成表达式
					byte[] res = memoryOwner.Memory.Span.Slice(0, length).ToArray();
					memoryOwner.Dispose();
					resolving.MesEnqueue(res);
				}
				await Task.Delay(2);
			}
		}, Token.Token);
	}

	private void Update()
	{
		if (!reconnecting)
		{
			if (Time.realtimeSinceStartup - lastPingTime >= 1f)
			{
				lastPingTime = Time.realtimeSinceStartup;
				SendRawPing();
			}
			if (Time.realtimeSinceStartup - lastRecvTime > ReconnectTimeout)
			{
				Debug.LogWarning((object)$"[状态] 超时：{ReconnectTimeout:F1}s 未收到服务器数据（本地帧 {LastFrame}），判定断线");
				Reconnect();
			}
		}
	}

	public bool RequestReplay(bool force = false)
	{
		if (Replaying)
		{
			return false;
		}
		if (!force && Time.realtimeSinceStartup - lastReplayRequest < 0.5f)
		{
			return false;
		}
		lastReplayRequest = Time.realtimeSinceStartup;
		ReplayRequest replayRequest = new ReplayRequest
		{
			FromFrame = LastFrame
		};
		byte[] array = MessageExtensions.ToByteArray((IMessage)(object)replayRequest);
		byte[] array2 = new byte[4 + array.Length];
		Buffer.BlockCopy(BitConverter.GetBytes(2), 0, array2, 0, 4);
		Buffer.BlockCopy(array, 0, array2, 4, array.Length);
		Debug.Log((object)$"[状态] 请求追帧：本地帧 {LastFrame} → 服务器");
		SendAsync(array2, array2.Length);
		return true;
	}

	public async void Reconnect()
	{
		if (!reconnecting)
		{
			reconnecting = true;
			reconnectCount++;
			Debug.LogWarning((object)$"[状态] 断线重连第 {reconnectCount} 次：重建 socket（源端口会变，conv 不变 = {conv}）");
			try
			{
				client.Dispose();
			}
			catch
			{
			}
			await Task.Delay(500);
			client = new UdpClient(0);
			kcp = new SimpleSegManager.Kcp(conv, (IKcpCallback)(object)this, (IRentable)null);
			((KcpCore<KcpSegment>)(object)kcp).NoDelay(1, 10, 2, 1);
			lastRecvTime = Time.realtimeSinceStartup;
			if ((Object)(object)ResolvingPakege.Instant != (Object)null)
			{
				ResolvingPakege.Instant.MesPackages.Clear();
			}
			Replaying = false;
			StartReciveClientUdpByte();
			SendHello();
			reconnecting = false;
		}
	}

	private void SendHello()
	{
		byte[] bytes = BitConverter.GetBytes(0);
		byte[] bytes2 = Encoding.UTF8.GetBytes("Hello, KCP Server!");
		byte[] array = new byte[bytes.Length + bytes2.Length];
		bytes.CopyTo(array.AsSpan());
		bytes2.CopyTo(array.AsSpan(bytes.Length));
		SendAsync(array, array.Length);
	}

	public void SendSyncCheck(int frame, int hash)
	{
		SyncCheck syncCheck = new SyncCheck
		{
			Frame = frame,
			Hash = hash
		};
		byte[] array = MessageExtensions.ToByteArray((IMessage)(object)syncCheck);
		byte[] array2 = new byte[4 + array.Length];
		Buffer.BlockCopy(BitConverter.GetBytes(5), 0, array2, 0, 4);
		Buffer.BlockCopy(array, 0, array2, 4, array.Length);
		SendAsync(array2, array2.Length);
	}

	public void SendStateSnapshot(int frame)
	{
		StateSnapshot stateSnapshot = GameManeger.Instance.CaptureSnapshot(frame);
		byte[] array = MessageExtensions.ToByteArray((IMessage)(object)stateSnapshot);
		byte[] array2 = new byte[4 + array.Length];
		Buffer.BlockCopy(BitConverter.GetBytes(6), 0, array2, 0, 4);
		Buffer.BlockCopy(array, 0, array2, 4, array.Length);
		SendAsync(array2, array2.Length);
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
			client.Send(new byte[1] { 9 }, 1, EndPoint);
		}
		catch
		{
		}
	}

	public void OnRawPong()
	{
		long num = Interlocked.Exchange(ref rawPingSentTicks, 0L);
		if (num != 0)
		{
			float num2 = (float)((double)(Clock.ElapsedTicks - num) * 1000.0 / (double)Stopwatch.Frequency);
			if (num2 < 0f)
			{
				num2 = 0f;
			}
			RttMs = ((RttMs < 0f) ? num2 : (RttMs * 0.5f + num2 * 0.5f));
		}
	}

	public void Output(IMemoryOwner<byte> buffer, int avalidLength)
	{
		if (NetBlocked)
		{
			buffer.Dispose();
			return;
		}
		Span<byte> span = buffer.Memory.Span;
		span = span.Slice(0, avalidLength);
		byte[] array = span.ToArray();
		client.SendAsync(array, array.Length, EndPoint);
		buffer.Dispose();
	}

	public async ValueTask<byte[]> ReceiveAsync()
	{
		var (memoryOwner, length) = ((Kcp<KcpSegment>)(object)kcp).TryRecv();
		while (memoryOwner == null)
		{
			await Task.Delay(10);
			(memoryOwner, length) = ((Kcp<KcpSegment>)(object)kcp).TryRecv();
		}
		if (length <= 0)
		{
			memoryOwner?.Dispose();
			return Array.Empty<byte>();
		}
		try
		{
			return memoryOwner.Memory.Slice(0, length).ToArray();
		}
		finally
		{
			memoryOwner?.Dispose();
		}
	}

	public void SendAsync(byte[] datagram, int bytes)
	{
		if (!NetBlocked)
		{
			((KcpCore<KcpSegment>)(object)kcp).Send((ReadOnlySpan<byte>)datagram.AsSpan().Slice(0, bytes), (object)null);
		}
	}

	public async void StartReciveClientUdpByte()
	{
		while (true)
		{
			try
			{
				UdpReceiveResult udpReceiveResult = await client.ReceiveAsync();
				if (!NetBlocked)
				{
					lastRecvTime = Time.realtimeSinceStartup;
					if (udpReceiveResult.Buffer.Length == 1 && udpReceiveResult.Buffer[0] == 9)
					{
						OnRawPong();
					}
					else
					{
						((KcpCore<KcpSegment>)(object)kcp).Input((ReadOnlySpan<byte>)udpReceiveResult.Buffer);
					}
				}
			}
			catch (Exception ex)
			{
				Exception e = ex;
				if (!reconnecting)
				{
					Debug.LogWarning((object)("[Kcp] 收包循环退出: " + e.Message));
				}
				break;
			}
		}
	}

	public void DIspose()
	{
		Token.Cancel();
		DisableTimerResolution();
	}

	[DllImport("winmm.dll", EntryPoint = "timeBeginPeriod")]
	private static extern uint WinTimeBeginPeriod(uint period);

	[DllImport("winmm.dll", EntryPoint = "timeEndPeriod")]
	private static extern uint WinTimeEndPeriod(uint period);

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
