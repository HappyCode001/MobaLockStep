// 职责：全局回调表（CDCount 多播，每个 Hero.Start 注册）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补成员注释，逻辑与字段保持不变
using System;
using UnityEngine;

/// <summary>全局回调表：逻辑帧路径（PhysicsWorld.Step）每帧统一 Invoke 一次。</summary>
public class DelegeteList : MonoBehaviour
{
	/// <summary>全局单例（Awake 赋值，PhysicsWorld.Step 每帧取用）。</summary>
	public static DelegeteList Instant;

	/// <summary>冷却回调：每个 Hero.Start 各自 += 一个，每逻辑帧调用一次（--CD）。</summary>
	public Action CDCount;

	private void Awake()
	{
		Instant = this;
	}
}
