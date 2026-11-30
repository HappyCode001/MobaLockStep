// 职责：收包→主线程分发（mesType 0/1/3，帧号校验）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using System.Collections.Concurrent;
using UnityEngine;

public class ResolvingPakege : MonoBehaviour
{
	public ConcurrentQueue<byte[]> MesPackages = new ConcurrentQueue<byte[]>();

	public static ResolvingPakege Instant;

	public GameObject room;

	private int count = 0;

	private void Awake()
	{
		Instant = this;
	}

	private void Update()
	{
		for (int i = 0; i < 32; i++)
		{
			if (!MesPackages.TryDequeue(out var result))
			{
				break;
			}
			Resolve(result);
		}
	}

	public void Resolve(byte[] bytes)
	{
		switch (BitConverter.ToInt32(bytes, 0))
		{
		case 0:
		{
			Debug.Log((object)"  Connected to KCP Server.");
			PlayerList playerList = PlayerList.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
			Debug.Log((object)($"[状态] 握手成功，房间 {playerList.PlayerID.Count} 人：" + ((playerList.PlayerID.Count >= 2) ? "对局存在，进入并追帧" : "暂无对局，等待")));
			if (!playerList.PlayerID.Contains(KcpClient.Instance.conv.ToString()))
			{
				Debug.Log((object)"[状态] 快照里还没有自己，等待正式开局广播");
				break;
			}
			if (playerList.PlayerID.Count > 0)
			{
				GameManeger.Instance.InitHero(playerList);
			}
			if (playerList.PlayerID.Count >= 2)
			{
				KcpClient.Instance.RequestReplay();
			}
			break;
		}
		case 1:
		{
			Herolist herolist = Herolist.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
			int num2 = ((herolist.Players.Count > 0) ? herolist.Players[0].FrameID : 0);
			if (num2 > KcpClient.Instance.LastFrame + 1)
			{
				if (KcpClient.Instance.RequestReplay())
				{
					Debug.LogWarning((object)$"[状态] 帧不连续：本地 {KcpClient.Instance.LastFrame} → 收到 {num2}，已请求补帧");
				}
			}
			else
			{
				ApplyFrame(herolist, log: true);
			}
			break;
		}
		case 3:
		{
			FrameBatch frameBatch = FrameBatch.Parser.ParseFrom(bytes, 4, bytes.Length - 4);
			int lastFrame = KcpClient.Instance.LastFrame;
			KcpClient.Instance.Replaying = true;
			if (frameBatch.Snapshot != null)
			{
				GameManeger.Instance.ApplySnapshot(frameBatch.Snapshot);
				KcpClient.Instance.LastFrame = frameBatch.Snapshot.Frame;
				Debug.Log((object)$"[状态] 关键帧：本地 {lastFrame} → 帧 {frameBatch.Snapshot.Frame}（位置/血量直接覆盖）");
			}
			int num = 0;
			foreach (Herolist frame in frameBatch.Frames)
			{
				if (ApplyFrame(frame, log: false))
				{
					num++;
				}
			}
			KcpClient.Instance.Replaying = false;
			Debug.Log((object)$"[状态] 追帧：本地 {lastFrame} → {KcpClient.Instance.LastFrame}（回放 {num}/{frameBatch.Frames.Count} 帧，服务端帧 {frameBatch.ServerFrame}）");
			if (frameBatch.Frames.Count > 0 && KcpClient.Instance.LastFrame < frameBatch.ServerFrame)
			{
				KcpClient.Instance.RequestReplay(force: true);
			}
			break;
		}
		case 2:
			break;
		}
	}

	private bool ApplyFrame(Herolist hl, bool log)
	{
		int num = ((hl.Players.Count > 0) ? hl.Players[0].FrameID : KcpClient.Instance.LastFrame);
		if (num <= KcpClient.Instance.LastFrame)
		{
			return false;
		}
		GameManeger.Instance.DateAssign(hl, log);
		KcpClient.Instance.LastFrame = num;
		if (!KcpClient.Instance.Replaying && num % 5 == 0)
		{
			KcpClient.Instance.SendSyncCheck(num, GameManeger.Instance.ComputeStateHash());
		}
		if (!KcpClient.Instance.Replaying && num % 75 == 0 && GameManeger.Instance.HeroTb.Count >= 2)
		{
			KcpClient.Instance.SendStateSnapshot(num);
		}
		return true;
	}

	public void MesEnqueue(byte[] values)
	{
		MesPackages.Enqueue(values);
	}
}
