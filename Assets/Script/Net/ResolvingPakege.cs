// 职责：收包→主线程分发（mesType 0/1/3，帧号校验）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：按 mesType 拆成三个私有方法、去掉没用的计数器字段、
//          每个报文先验长度、单例取值改成局部变量缓存（空引用只判一次）
using System;
using System.Collections.Concurrent;
using UnityEngine;

public class ResolvingPakege : MonoBehaviour
{
	/// <summary>收包线程入队、主线程出队（跨线程只走这一个队列）</summary>
	public ConcurrentQueue<byte[]> MesPackages = new ConcurrentQueue<byte[]>();

	public static ResolvingPakege Instant;

	/// <summary>每帧最多处理的报文数，防止大补帧时一帧卡死</summary>
	private const int MaxPacketsPerFrame = 32;

	/// <summary>每 5 帧上报一次状态校验和</summary>
	private const int SyncCheckInterval = 5;

	/// <summary>每 75 帧（5 秒）上传一次关键帧快照</summary>
	private const int SnapshotInterval = 75;

	private void Awake()
	{
		Instant = this;
	}

	private void Update()
	{
		for (int i = 0; i < MaxPacketsPerFrame; i++)
		{
			if (!MesPackages.TryDequeue(out var packet))
			{
				break;
			}
			Resolve(packet);
		}
	}

	public void Resolve(byte[] bytes)
	{
		if (bytes == null || bytes.Length < 4)
		{
			return;
		}
		switch (BitConverter.ToInt32(bytes, 0))
		{
		case 0:
			ResolvePlayerList(bytes);
			break;
		case 1:
			ResolveRealtimeFrame(bytes);
			break;
		case 3:
			ResolveFrameBatch(bytes);
			break;
		case 2:
		default:
			break;
		}
	}

	/// <summary>type 0：房间名单 → 清场重建英雄 → 请求补帧（重连也走这里）</summary>
	private void ResolvePlayerList(byte[] bytes)
	{
		KcpClient net = KcpClient.Instance;
		if (net == null)
		{
			return;
		}
		PlayerList playerList = PlayerList.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
		int count = playerList.PlayerID.Count;
		LogTags.Hello($"收到名单 {count} 人");
		LogTags.Room(count >= 2 ? $"房间开启（{count}/2）：{string.Join(",", playerList.PlayerID)}" : $"等待玩家（{count}/2）");
		if (!playerList.PlayerID.Contains(net.conv.ToString()))
		{
			LogTags.Room("名单里还没有自己，等待开局广播");
			return;
		}
		if (playerList.PlayerID.Count > 0)
		{
			GameManeger.Instance.InitHero(playerList);
		}
		if (playerList.PlayerID.Count >= 2)
		{
			net.RequestReplay();
		}
	}

	/// <summary>type 1：实时帧，必须和本地 LastFrame 严格连续，跳号就丢掉并请求补帧</summary>
	private void ResolveRealtimeFrame(byte[] bytes)
	{
		KcpClient net = KcpClient.Instance;
		if (net == null)
		{
			return;
		}
		Herolist herolist = Herolist.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
		int frame = ((herolist.Players.Count > 0) ? herolist.Players[0].FrameID : 0);
		if (frame > net.LastFrame + 1)
		{
			if (net.RequestReplay())
			{
				LogTags.ReplayWarn($"帧不连续：本地 {net.LastFrame} → 收到 {frame}，已请求补帧");
			}
			return;
		}
		ApplyFrame(herolist, log: true);
	}

	/// <summary>type 3：追帧批 = 关键帧快照（可选）+ 之后的增量帧，追不上就 force 连要</summary>
	private void ResolveFrameBatch(byte[] bytes)
	{
		KcpClient net = KcpClient.Instance;
		if (net == null)
		{
			return;
		}
		FrameBatch frameBatch = FrameBatch.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
		int lastFrame = net.LastFrame;
		net.Replaying = true;
		if (frameBatch.Snapshot != null)
		{
			GameManeger.Instance.ApplySnapshot(frameBatch.Snapshot);
			net.LastFrame = frameBatch.Snapshot.Frame;
			LogTags.Replay($"关键帧：本地 {lastFrame} → 帧 {frameBatch.Snapshot.Frame}（位置/血量直接覆盖）");
		}
		int applied = 0;
		foreach (Herolist frame in frameBatch.Frames)
		{
			if (ApplyFrame(frame, log: false))
			{
				applied++;
			}
		}
		net.Replaying = false;
		LogTags.Replay($"追帧：本地 {lastFrame} → {net.LastFrame}（回放 {applied}/{frameBatch.Frames.Count} 帧，服务端帧 {frameBatch.ServerFrame}）");
		if (frameBatch.Frames.Count > 0 && net.LastFrame < frameBatch.ServerFrame)
		{
			net.RequestReplay(force: true);
		}
	}

	/// <summary>
	/// 应用一帧：只接受「比本地新」的帧（追帧批允许跳号）；实时帧另外由调用方保证连续。
	/// 回放期间不上报校验/快照，避免把中间状态当成权威状态发出去。
	/// </summary>
	private bool ApplyFrame(Herolist hl, bool log)
	{
		KcpClient net = KcpClient.Instance;
		if (net == null)
		{
			return false;
		}
		int frame = ((hl.Players.Count > 0) ? hl.Players[0].FrameID : net.LastFrame);
		if (frame <= net.LastFrame)
		{
			return false;
		}
		GameManeger.Instance.DateAssign(hl, log);
		net.LastFrame = frame;
		if (net.Replaying)
		{
			return true;
		}
		if (frame % SyncCheckInterval == 0)
		{
			net.SendSyncCheck(frame, GameManeger.Instance.ComputeStateHash());
		}
		if (frame % SnapshotInterval == 0 && GameManeger.Instance.HeroTb.Count >= 2)
		{
			net.SendStateSnapshot(frame);
		}
		return true;
	}

	/// <summary>收包线程调用（线程安全队列）</summary>
	public void MesEnqueue(byte[] values)
	{
		MesPackages.Enqueue(values);
	}
}
