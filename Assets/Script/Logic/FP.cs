// 职责：Q16.16 定点数（long Raw，逻辑层唯一数值类型）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补 public 成员注释、魔法数字改 private const（定点数学逐行保持原样）
using System;

public struct FP : IEquatable<FP>, IComparable<FP>
{
	// 小数位数：Q16.16 固定为 16，改它等于换定点格式（禁止改动）
	public const int SHIFT = 16;

	// 缩放因子 2^16 = 65536（原反编译遗留常量，供 FromInt 使用）
	private const long SCALE = 65536L;

	// 开方用的牛顿迭代次数（原值 10）
	private const int SQRT_ITERATIONS = 10;

	// 极小值的除数（原值 10000f）
	private const float EPSILON_DIVISOR = 10000f;

	// 原始定点值：真实值 = Raw / 65536
	public long Raw;

	// 直接用原始定点值构造（不做任何缩放）
	public FP(long rawValue)
	{
		Raw = rawValue;
	}

	// 0
	public static FP Zero => new FP(0L);

	// 1（raw = 65536）
	public static FP One => new FP(65536L);

	// 浮点 → 定点（唯一的浮点入口，截断取整）
	public static FP FromFloat(float value)
	{
		return new FP((long)(value * 65536f));
	}

	// 定点 → 浮点（唯一的浮点出口）
	public float ToFloat()
	{
		return (float)Raw / 65536f;
	}

	// 极小值（原实现：One / FromFloat(10000f)）
	public static FP EPSLON()
	{
		return One / FromFloat(EPSILON_DIVISOR);
	}

	// 牛顿迭代开方；value <= 0 时返回 0
	public static FP Sqrt(FP value)
	{
		if (value.Raw <= 0)
		{
			return Zero;
		}
		FP fP = value;
		for (int i = 0; i < SQRT_ITERATIONS; i++)
		{
			fP = (fP + value / fP) / FromInt(2);
		}
		return fP;
	}

	// 整数 → 定点
	public static FP FromInt(int value)
	{
		return new FP((long)value * SCALE);
	}

	// 定点加（raw 直接相加）
	public static FP operator +(FP a, FP b)
	{
		return new FP(a.Raw + b.Raw);
	}

	// 定点减（raw 直接相减）
	public static FP operator -(FP a, FP b)
	{
		return new FP(a.Raw - b.Raw);
	}

	// 取负
	public static FP operator -(FP a)
	{
		return new FP(-a.Raw);
	}

	// 定点乘：raw 相乘后右移 16 位
	public static FP operator *(FP a, FP b)
	{
		return new FP(a.Raw * b.Raw >> 16);
	}

	// 定点除：被除数左移 16 位后整除
	public static FP operator /(FP a, FP b)
	{
		return new FP((a.Raw << 16) / b.Raw);
	}

	// 相等（只比 raw）
	public static bool operator ==(FP a, FP b)
	{
		return a.Raw == b.Raw;
	}

	// 不等（只比 raw）
	public static bool operator !=(FP a, FP b)
	{
		return a.Raw != b.Raw;
	}

	// 大于
	public static bool operator >(FP a, FP b)
	{
		return a.Raw > b.Raw;
	}

	// 小于
	public static bool operator <(FP a, FP b)
	{
		return a.Raw < b.Raw;
	}

	// 大于等于
	public static bool operator >=(FP a, FP b)
	{
		return a.Raw >= b.Raw;
	}

	// 小于等于
	public static bool operator <=(FP a, FP b)
	{
		return a.Raw <= b.Raw;
	}

	// 取绝对值（按 raw 判断符号）
	public static FP Abs(FP value)
	{
		return new FP((value.Raw < 0) ? (-value.Raw) : value.Raw);
	}

	// 装箱相等（转 IEquatable 实现）
	public override bool Equals(object obj)
	{
		return obj is FP other && Equals(other);
	}

	// 按 raw 判断相等
	public bool Equals(FP other)
	{
		return Raw == other.Raw;
	}

	// 哈希：直接用 raw
	public override int GetHashCode()
	{
		return Raw.GetHashCode();
	}

	// 按 raw 比较大小
	public int CompareTo(FP other)
	{
		return Raw.CompareTo(other.Raw);
	}

	// 显示为 5 位小数的浮点值（调试用）
	public override string ToString()
	{
		return ToFloat().ToString("F5");
	}
}
