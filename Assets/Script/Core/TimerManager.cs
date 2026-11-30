// 职责：帧级倒计时回调队列（攻击第 4 帧判定）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转/多余 using，局部变量改名并补注释，回调顺序不变
using System;
using System.Collections.Generic;
using UnityEngine;

/// <summary>帧级倒计时回调队列：每逻辑帧 Tick 一次，按帧数触发回调（不做时间累积）。</summary>
public class TimerManager : MonoBehaviour
{
	private List<FrameTimer> timers = new List<FrameTimer>();

	/// <summary>全局单例（Awake 赋值；GameManeger 每个逻辑帧调 Tick）。</summary>
	public static TimerManager Instance { get; private set; }

	private void Awake()
	{
		if (Instance != null && Instance != this)
		{
			Destroy(gameObject);
			return;
		}
		Instance = this;
	}

	/// <summary>登记一个「delayFrames 帧后执行」的回调（首次 Tick 就递减 1）。</summary>
	public void SetFrameTimer(int delayFrames, Action callback)
	{
		timers.Add(new FrameTimer
		{
			remainFrames = delayFrames,
			func = callback
		});
	}

	/// <summary>逻辑帧推进：从后往前递减，到期先移出队列再回调（与原作者顺序一致）。</summary>
	public void Tick()
	{
		for (int i = timers.Count - 1; i >= 0; i--)
		{
			FrameTimer timer = timers[i];
			timer.remainFrames--;
			if (timer.remainFrames <= 0)
			{
				timers.RemoveAt(i);
				timer.func?.Invoke();
			}
		}
	}
}
