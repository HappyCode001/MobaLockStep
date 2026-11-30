// 职责：扩展方法（ToFP/Truncate/ForEach 等）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补注释、收敛代码格式，方法名/签名与行为保持不变
using System;
using System.Collections.Generic;

/// <summary>通用扩展方法集合：定点数转换、字符串截断、浮点近似比较、就地 Clamp。</summary>
public static class MyExtansions
{
	/// <summary>float → 定点数（Q16.16）的唯一入口之一。</summary>
	public static FP ToFP(this float value)
	{
		return FP.FromFloat(value);
	}

	/// <summary>超长字符串截断，追加省略号；null/空串返回空串。</summary>
	public static string Truncate(this string text, int maxLength, string ellipsis = "...")
	{
		if (string.IsNullOrEmpty(text) || text.Length <= maxLength)
		{
			return text ?? string.Empty;
		}
		return text.Substring(0, maxLength) + ellipsis;
	}

	/// <summary>浮点近似相等（默认 1E-06 容差）。</summary>
	public static bool IsApproximatelyEqual(this float a, float b, float epsilon = 1E-06f)
	{
		return MathF.Abs(a - b) < epsilon;
	}

	/// <summary>遍历（保留原作者风格；热路径请直接用 for/foreach 避免委托分配）。</summary>
	public static void ForEach<T>(this IEnumerable<T> source, Action<T> action)
	{
		foreach (T item in source)
		{
			action(item);
		}
	}

	/// <summary>就地 Clamp ref 变量（不产生返回值分配）。</summary>
	public static void ClampInPlace(this ref float value, float min, float max)
	{
		if (value < min)
		{
			value = min;
		}
		else if (value > max)
		{
			value = max;
		}
	}
}
