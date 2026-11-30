// 职责：定点三角函数（参数/返回均为「度」，360 项查表）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：魔法数字提取为 private const、局部变量语义化（查表与插值逻辑逐行未动）
using System;

public static class FPMathf
{
	// 查表的整度数上限（0..360，含 360 度端点）
	private const int TABLE_SIZE = 360;

	// 一整圈对应的定点 raw：360 度 << 16
	private const long FULL_TURN_RAW = 23592960L;

	// 90 度对应的定点 raw：90 度 << 16
	private const long QUARTER_TURN_RAW = 5898240L;

	// 取度数小数部分的掩码（0xFFFF）
	private const long FRAC_MASK = 65535L;

	// 表项刻度：1.0 对应的整数刻度
	private const double TABLE_SCALE = 65536.0;

	// 0..360 度的 sin 定点值，步长 1 度（共 361 项）
	private static readonly long[] SinTable;

	// PI 的定点值（度制三角函数用不到，原公开字段保留）
	public static readonly FP PI;

	static FPMathf()
	{
		SinTable = new long[TABLE_SIZE + 1];
		PI = FP.FromFloat(MathF.PI);
		for (int i = 0; i <= TABLE_SIZE; i++)
		{
			double a = (double)i * Math.PI / 180.0;
			SinTable[i] = (long)Math.Round(Math.Sin(a) * TABLE_SCALE);
		}
	}

	// 正弦：degree 为「度」，查表 + 线性插值
	public static FP Sin(FP degree)
	{
		long normalized = Normalize(degree.Raw);
		int deg = (int)(normalized >> 16);
		long frac = normalized & FRAC_MASK;
		long lo = SinTable[deg];
		long hi = SinTable[deg + 1];
		long rawValue = lo + ((hi - lo) * frac >> 16);
		return new FP(rawValue);
	}

	// 余弦：sin(degree + 90 度)
	public static FP Cos(FP degree)
	{
		return Sin(degree + new FP(QUARTER_TURN_RAW));
	}

	// 把角度 raw 归一到 [0, 360) 度
	private static long Normalize(long degRaw)
	{
		long deg = degRaw % FULL_TURN_RAW;
		if (deg < 0)
		{
			deg += FULL_TURN_RAW;
		}
		return deg;
	}

	// 夹取到 [min, max]；注意 min > max 时按原行为抛 ArgumentException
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
