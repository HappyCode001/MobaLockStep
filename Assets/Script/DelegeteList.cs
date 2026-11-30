// 职责：全局回调表（CDCount 多播，每个 Hero.Start 注册）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using UnityEngine;

public class DelegeteList : MonoBehaviour
{
	public static DelegeteList Instant;

	public Action CDCount;

	private void Awake()
	{
		Instant = this;
	}
}
