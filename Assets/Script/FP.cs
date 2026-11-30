// 职责：Q16.16 定点数（long Raw，逻辑层唯一数值类型）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;

public struct FP : IEquatable<FP>, IComparable<FP>
{
	public const int SHIFT = 16;

	private const long SCALE = 65536L;

	public long Raw;

	// ★ [恢复] ILSpy 输出了 C# 12 主构造函数，Unity 2022.3 只支持 C# 9，改回显式构造函数
	public FP(long rawValue)
	{
		Raw = rawValue;
	}

	public static FP Zero => new FP(0L);

	public static FP One => new FP(65536L);

	public static FP FromFloat(float value)
	{
		return new FP((long)(value * 65536f));
	}

	public float ToFloat()
	{
		return (float)Raw / 65536f;
	}

	public static FP EPSLON()
	{
		return One / FromFloat(10000f);
	}

	public static FP Sqrt(FP value)
	{
		if (value.Raw <= 0)
		{
			return Zero;
		}
		FP fP = value;
		for (int i = 0; i < 10; i++)
		{
			fP = (fP + value / fP) / FromInt(2);
		}
		return fP;
	}

	public static FP FromInt(int value)
	{
		return new FP((long)value * 65536L);
	}

	public static FP operator +(FP a, FP b)
	{
		return new FP(a.Raw + b.Raw);
	}

	public static FP operator -(FP a, FP b)
	{
		return new FP(a.Raw - b.Raw);
	}

	public static FP operator -(FP a)
	{
		return new FP(-a.Raw);
	}

	public static FP operator *(FP a, FP b)
	{
		return new FP(a.Raw * b.Raw >> 16);
	}

	public static FP operator /(FP a, FP b)
	{
		return new FP((a.Raw << 16) / b.Raw);
	}

	public static bool operator ==(FP a, FP b)
	{
		return a.Raw == b.Raw;
	}

	public static bool operator !=(FP a, FP b)
	{
		return a.Raw != b.Raw;
	}

	public static bool operator >(FP a, FP b)
	{
		return a.Raw > b.Raw;
	}

	public static bool operator <(FP a, FP b)
	{
		return a.Raw < b.Raw;
	}

	public static bool operator >=(FP a, FP b)
	{
		return a.Raw >= b.Raw;
	}

	public static bool operator <=(FP a, FP b)
	{
		return a.Raw <= b.Raw;
	}

	public static FP Abs(FP value)
	{
		return new FP((value.Raw < 0) ? (-value.Raw) : value.Raw);
	}

	public override bool Equals(object obj)
	{
		return obj is FP other && Equals(other);
	}

	public bool Equals(FP other)
	{
		return Raw == other.Raw;
	}

	public override int GetHashCode()
	{
		return Raw.GetHashCode();
	}

	public int CompareTo(FP other)
	{
		return Raw.CompareTo(other.Raw);
	}

	public override string ToString()
	{
		return ToFloat().ToString("F5");
	}
}
