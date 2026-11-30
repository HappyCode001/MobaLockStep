// 职责：帧级倒计时回调队列（攻击第 4 帧判定）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using System.Collections.Generic;
using UnityEngine;
using Object = UnityEngine.Object;

public class TimerManager : MonoBehaviour
{
	private List<FrameTimer> timers = new List<FrameTimer>();

	public static TimerManager Instance { get; private set; }

	private void Awake()
	{
		if ((Object)(object)Instance != (Object)null && (Object)(object)Instance != (Object)(object)this)
		{
			Object.Destroy((Object)(object)((Component)this).gameObject);
		}
		else
		{
			Instance = this;
		}
	}

	public void SetFrameTimer(int delayFrames, Action callback)
	{
		timers.Add(new FrameTimer
		{
			remainFrames = delayFrames,
			func = callback
		});
	}

	public void Tick()
	{
		for (int num = timers.Count - 1; num >= 0; num--)
		{
			FrameTimer frameTimer = timers[num];
			frameTimer.remainFrames--;
			if (frameTimer.remainFrames <= 0)
			{
				timers.RemoveAt(num);
				frameTimer.func?.Invoke();
			}
		}
	}
}
