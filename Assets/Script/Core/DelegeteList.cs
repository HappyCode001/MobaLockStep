// 职责：全局回调表（CDCount 多播，每个 Hero.Start 注册）
using System;
using UnityEngine;

/// <summary>全局回调表：逻辑帧路径（PhysicsWorld.Step）每帧统一 Invoke 一次。</summary>
public class DelegeteList : MonoBehaviour
{
	/// <summary>全局单例（Awake 赋值，PhysicsWorld.Step 每帧取用）。</summary>
	public static DelegeteList Instant;

	/// <summary>冷却回调：每个 Hero.Start 各自 += 一个，每逻辑帧调用一次（--CD）。</summary>
	public Action CDCount;

	public Action<string> Connect;

    private void Awake()
	{
		Instant = this;
	}
}
