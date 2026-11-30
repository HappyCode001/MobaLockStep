using System;
using UnityEngine;

public static class CollisionArithmetic
{
	public static bool Collide(Shape a, Shape b, out FPVector2 n, out FP d)
	{
		(Shape, Shape) tuple = (a, b);
		(Shape, Shape) tuple2 = tuple;
		var (shape, _) = tuple2;
		if (shape is Circle circle)
		{
			Shape item = tuple2.Item2;
			if (item is Circle cb)
			{
				return CircleVsCircle(circle, cb, out n, out d);
			}
			if (item is Box cb2)
			{
				Circle ca = circle;
				return CircleVsBox(ca, cb2, out n, out d);
			}
		}
		else if (shape is Box box)
		{
			Shape item = tuple2.Item2;
			if (item is Circle circle2)
			{
				Circle ca2 = circle2;
				return CircleVsBox(ca2, box, out n, out d);
			}
			if (item is Box box2)
			{
				Box ca3 = box;
				Box cb3 = box2;
				return BoxVsBox(ca3, cb3, out n, out d);
			}
		}
		throw new NotSupportedException();
	}

	private static bool BoxVsBox(Box ca, Box cb, out FPVector2 n, out FP d)
	{
		throw new NotImplementedException();
	}

	private static bool CircleVsBox(Circle ca, Box cb, out FPVector2 normal, out FP depth)
	{
		normal = FPVector2.Zero;
		depth = FP.Zero;
		FPVector2 fPVector = ca.pos - cb.pos;
		FP fP = fPVector.x * cb.Cos + fPVector.z * cb.Sin;
		FP fP2 = -fPVector.x * cb.Sin + fPVector.z * cb.Cos;
		FP x = cb.HalfExtents.x;
		FP z = cb.HalfExtents.z;
		FP radius = ca.Radius;
		FP fP3 = x + radius - FP.Abs(fP);
		if (fP3 < FP.Zero)
		{
			return false;
		}
		FP fP4 = z + radius - FP.Abs(fP2);
		if (fP4 < FP.Zero)
		{
			return false;
		}
		FP fP5 = FPMathf.Clamp(fP, -x, x);
		FP fP6 = FPMathf.Clamp(fP2, -z, z);
		FP fP7 = fP - fP5;
		FP fP8 = fP2 - fP6;
		FP fP9 = fP7 * fP7 + fP8 * fP8;
		if (fP9 > radius * radius)
		{
			return false;
		}
		FP fP10 = FP.Sqrt(fP9);
		FP fP11 = FP.EPSLON();
		FPVector2 fPVector2;
		FP fP12;
		if (fP10 <= fP11)
		{
			if (fP3 < fP4)
			{
				FP x2 = ((fP >= FP.Zero) ? FP.One : (-FP.One));
				fPVector2 = new FPVector2(x2, FP.Zero);
				fP12 = fP3;
			}
			else
			{
				FP z2 = ((fP2 >= FP.Zero) ? FP.One : (-FP.One));
				fPVector2 = new FPVector2(FP.Zero, z2);
				fP12 = fP4;
			}
		}
		else
		{
			FP fP13 = radius - fP10;
			if (fP13 <= fP3 && fP13 <= fP4)
			{
				fPVector2 = new FPVector2(fP7 / fP10, fP8 / fP10);
				fP12 = fP13;
			}
			else if (fP3 <= fP4)
			{
				FP x3 = ((fP >= FP.Zero) ? FP.One : (-FP.One));
				fPVector2 = new FPVector2(x3, FP.Zero);
				fP12 = fP3;
			}
			else
			{
				FP z3 = ((fP2 >= FP.Zero) ? FP.One : (-FP.One));
				fPVector2 = new FPVector2(FP.Zero, z3);
				fP12 = fP4;
			}
		}
		normal = new FPVector2(fPVector2.x * cb.Cos - fPVector2.z * cb.Sin, fPVector2.x * cb.Sin + fPVector2.z * cb.Cos);
		depth = fP12;
		return true;
	}

	private static bool CircleVsCircle(Circle ca, Circle cb, out FPVector2 normal, out FP depth)
	{
		//IL_007f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		normal = FPVector2.Zero;
		depth = FP.Zero;
		FPVector2 fPVector = cb.pos - ca.pos;
		FP fP = ca.Radius + cb.Radius;
		FP fP2 = fPVector.Magnitude();
		if (fP2 > fP * fP)
		{
			return false;
		}
		if (fP2 <= FP.EPSLON())
		{
			Debug.LogWarning((object)("CircleVsCircle: 两个圆心重合，无法计算碰撞法线和穿透深度！" + ((object)ca.pos.ToVecter2()/*cast due to constrained. prefix*/).ToString() + "-------" + ((object)cb.pos.ToVecter2()/*cast due to constrained. prefix*/).ToString()));
			normal = new FPVector2(FP.One, FP.Zero);
			depth = fP;
			return true;
		}
		FP fP3 = FP.Sqrt(fP2);
		normal = new FPVector2(fPVector.x / fP3, fPVector.z / fP3);
		depth = fP - fP3;
		return true;
	}
}
