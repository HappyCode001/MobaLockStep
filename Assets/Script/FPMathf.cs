// 职责：定点三角函数（参数/返回均为「度」，360 项查表）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;

public static class FPMathf
{
	private const int TABLE_SIZE = 360;

	private static readonly long[] SinTable;

	public static readonly FP PI;

	static FPMathf()
	{
		SinTable = new long[361];
		PI = FP.FromFloat(MathF.PI);
		for (int i = 0; i <= 360; i++)
		{
			double a = (double)i * Math.PI / 180.0;
			SinTable[i] = (long)Math.Round(Math.Sin(a) * 65536.0);
		}
	}

	public static FP Sin(FP degree)
	{
		long num = Normalize(degree.Raw);
		int num2 = (int)(num >> 16);
		long num3 = num & 0xFFFF;
		long num4 = SinTable[num2];
		long num5 = SinTable[num2 + 1];
		long rawValue = num4 + ((num5 - num4) * num3 >> 16);
		return new FP(rawValue);
	}

	public static FP Cos(FP degree)
	{
		return Sin(degree + new FP(5898240L));
	}

	private static long Normalize(long degRaw)
	{
		long num = degRaw % 23592960;
		if (num < 0)
		{
			num += 23592960;
		}
		return num;
	}

	public static FP Clamp(FP value, FP min, FP max)
	{
		if (min > max)
		{
			throw new ArgumentException("min 不能大于 max");
		}
		if (value < min)
		{
			return min;
		}
		if (value > max)
		{
			return max;
		}
		return value;
	}
}
