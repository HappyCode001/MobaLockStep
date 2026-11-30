using UnityEngine;

public struct FPVector2
{
	public FP x;

	public FP z;

	public static FPVector2 Zero => new FPVector2(FP.Zero, FP.Zero);

	public static FPVector2 Ew => new FPVector2(FP.One, FP.One);

	public FPVector2(FP X, FP Z)
	{
		x = X;
		z = Z;
	}

	public FPVector2(float X, float Z)
	{
		x = FP.FromFloat(X);
		z = FP.FromFloat(Z);
	}

	public Vector3 ToVecter3()
	{
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		return new Vector3(x.ToFloat(), 0f, z.ToFloat());
	}

	public Vector2 ToVecter2()
	{
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		return new Vector2(x.ToFloat(), z.ToFloat());
	}

	public static FPVector2 operator *(FPVector2 fPVector2, FP fP)
	{
		return new FPVector2(fPVector2.x * fP, fPVector2.z * fP);
	}

	public static FPVector2 operator /(FPVector2 fPVector2, FP fP)
	{
		return new FPVector2(fPVector2.x / fP, fPVector2.z / fP);
	}

	public static FPVector2 operator +(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x + fP2.x, fP2.z + fP1.z);
	}

	public static FPVector2 operator *(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x * fP2.x, fP2.z * fP1.z);
	}

	public static FPVector2 operator -(FPVector2 fP1, FPVector2 fP2)
	{
		return new FPVector2(fP1.x - fP2.x, fP1.z - fP2.z);
	}

	public static FPVector2 operator -(FPVector2 fP1)
	{
		return new FPVector2(-fP1.x, -fP1.z);
	}

	public static FP Dot(FPVector2 distans, FPVector2 normal)
	{
		return distans.x * normal.x + distans.z * normal.z;
	}

	public static FP Cross(FPVector2 distans, FPVector2 normal)
	{
		return distans.x * normal.z - distans.z * normal.x;
	}

	public static FPVector2 Normalization(FPVector2 normal)
	{
		return new FPVector2(normal.x * normal.x / (normal.x * normal.x + normal.z * normal.z), normal.z * normal.z / (normal.x * normal.x + normal.z * normal.z));
	}

	public FP Magnitude()
	{
		return FP.Sqrt(x * x + z * z);
	}

	public void DebugVaule()
	{
		Debug.Log((object)$"({x},{z})");
	}
}
