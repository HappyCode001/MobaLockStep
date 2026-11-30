// 职责：定点二维向量（x/z 平面）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去掉 Debug 的装箱强转，补成员注释（运算逻辑未动）
using UnityEngine;

public struct FPVector2
{
	// X 分量（对应世界 X 轴）
	public FP x;

	// Z 分量（对应世界 Z 轴）
	public FP z;

	// 零向量
	public static FPVector2 Zero => new FPVector2(FP.Zero, FP.Zero);

	// 全一分向量（原命名 Ew，保留）
	public static FPVector2 Ew => new FPVector2(FP.One, FP.One);

	// 定点分量构造
	public FPVector2(FP X, FP Z)
	{
		x = X;
		z = Z;
	}

	// 浮点分量构造（内部转定点，表现层用）
	public FPVector2(float X, float Z)
	{
		x = FP.FromFloat(X);
		z = FP.FromFloat(Z);
	}

	// 转 Unity 世界坐标（y 恒为 0）
	public Vector3 ToVecter3()
	{
		return new Vector3(x.ToFloat(), 0f, z.ToFloat());
	}

	// 转 Unity 二维坐标
	public Vector2 ToVecter2()
	{
		return new Vector2(x.ToFloat(), z.ToFloat());
	}

	// 缩放
	public static FPVector2 operator *(FPVector2 fPVector2, FP fP)
	{
		return new FPVector2(fPVector2.x * fP, fPVector2.z * fP);
	}

	// 缩小
	public static FPVector2 operator /(FPVector2 fPVector2, FP fP)
	{
		return new FPVector2(fPVector2.x / fP, fPVector2.z / fP);
	}

	// 相加
	public static FPVector2 operator +(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x + fP2.x, fP2.z + fP1.z);
	}

	// 分量相乘（逐分量）
	public static FPVector2 operator *(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x * fP2.x, fP2.z * fP1.z);
	}

	// 相减
	public static FPVector2 operator -(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x - fP2.x, fP1.z - fP2.z);
	}

	// 取负
	public static FPVector2 operator -(FPVector2 fP1)
	{
		return new FPVector2(-fP1.x, -fP1.z);
	}

	// 点积
	public static FP Dot(FPVector2 distans, FPVector2 normal)
	{
		return distans.x * normal.x + distans.z * normal.z;
	}

	// 二维叉积（z 分量）
	public static FP Cross(FPVector2 distans, FPVector2 normal)
	{
		return distans.x * normal.z - distans.z * normal.x;
	}

	// 注意：这不是归一化——返回 (x²/(x²+z²), z²/(x²+z²))；
	// 既有缺陷（见 AGENTS 已知坑 5），本次不修；Circle.GetDirect 已不再调用它。
	public static FPVector2 Normalization(FPVector2 normal)
	{
		return new FPVector2(normal.x * normal.x / (normal.x * normal.x + normal.z * normal.z), normal.z * normal.z / (normal.x * normal.x + normal.z * normal.z));
	}

	// 模长（对 x²+z² 开方）
	public FP Magnitude()
	{
		return FP.Sqrt(x * x + z * z);
	}

	// 调试打印（原命名 Vaule 保留）
	public void DebugVaule()
	{
		Debug.Log($"({x},{z})");
	}
}
