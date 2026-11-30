// 职责：帧计时辅助（按帧倒计时）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补成员注释，逻辑与字段保持不变
using System;

/// <summary>帧计时数据：TimerManager.SetFrameTimer 创建、Tick 每逻辑帧递减一次。</summary>
public class FrameTimer
{
	/// <summary>剩余帧数（每逻辑帧 -1，≤0 时触发 func 并从队列移除）。</summary>
	public int remainFrames;

	/// <summary>到期回调。</summary>
	public Action func;

	/// <summary>原作者保留的有效标记，当前 Tick 未读取（保持原样，勿删字段）。</summary>
	public bool valid = true;
}
