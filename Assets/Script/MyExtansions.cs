// 职责：扩展方法（ToFP/Truncate/ForEach 等）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using System.Collections.Generic;

public static class MyExtansions
{
	public static FP ToFP(this float value)
	{
		return FP.FromFloat(value);
	}

	public static string Truncate(this string text, int maxLength, string ellipsis = "...")
	{
		if (string.IsNullOrEmpty(text) || text.Length <= maxLength)
		{
			return text ?? string.Empty;
		}
		return text.Substring(0, maxLength) + ellipsis;
	}

	public static bool IsApproximatelyEqual(this float a, float b, float epsilon = 1E-06f)
	{
		return MathF.Abs(a - b) < epsilon;
	}

	public static void ForEach<T>(this IEnumerable<T> source, Action<T> action)
	{
		foreach (T item in source)
		{
			action(item);
		}
	}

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
