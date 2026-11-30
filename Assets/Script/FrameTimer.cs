// 职责：帧计时辅助（按帧倒计时）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;

public class FrameTimer
{
	public int remainFrames;

	public Action func;

	public bool valid = true;
}
