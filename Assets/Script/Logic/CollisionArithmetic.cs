// 职责：碰撞检测与解算（圆/圆、扇形、盒）
using System;
using UnityEngine;

public static class CollisionArithmetic
{
	// 形状为 null 时的一次性告警标志
	private static bool warnedNullShape;

	// 通用入口：按形状类型分派；未知组合抛 NotSupportedException
	public static bool Collide(Shape a, Shape b, out FPVector2 n, out FP d)
	{
		if (a == null || b == null)
		{
			if (!warnedNullShape)
			{
				warnedNullShape = true;
				Debug.LogWarning("CollisionArithmetic.Collide: 形状为 null，按未碰撞处理");
			}
			n = FPVector2.Zero;
			d = FP.Zero;
			return false;
		}
		if (a is Circle ca)
		{
			if (b is Circle cb)
			{
				return CircleVsCircle(ca, cb, out n, out d);
			}
			if (b is Box boxB)
			{
				return CircleVsBox(ca, boxB, out n, out d);
			}
		}
		else if (a is Box boxA)
		{
			if (b is Circle cb)
			{
				return CircleVsBox(cb, boxA, out n, out d);
			}
			if (b is Box boxB)
			{
				return BoxVsBox(boxA, boxB, out n, out d);
			}
		}
		throw new NotSupportedException();
	}

	// 未实现：矩形互撞抛 NotImplementedException
	private static bool BoxVsBox(Box ca, Box cb, out FPVector2 n, out FP d)
	{
		throw new NotImplementedException();
	}

	// 圆 vs 盒：在盒的局部坐标系里算，最后把法线转回世界坐标
	private static bool CircleVsBox(Circle ca, Box cb, out FPVector2 normal, out FP depth)
	{
		normal = FPVector2.Zero;
		depth = FP.Zero;
		FPVector2 delta = ca.pos - cb.pos;
		// 世界 → 盒局部（旋转矩阵转置）
		FP localX = delta.x * cb.Cos + delta.z * cb.Sin;
		FP localZ = -delta.x * cb.Sin + delta.z * cb.Cos;
		FP halfX = cb.HalfExtents.x;
		FP halfZ = cb.HalfExtents.z;
		FP radius = ca.Radius;
		// 两条局部轴上的分离量，任一为负即不相交
		FP overlapX = halfX + radius - FP.Abs(localX);
		if (overlapX < FP.Zero)
		{
			return false;
		}
		FP overlapZ = halfZ + radius - FP.Abs(localZ);
		if (overlapZ < FP.Zero)
		{
			return false;
		}
		// 盒上离圆心最近的点
		FP closestX = FPMathf.Clamp(localX, -halfX, halfX);
		FP closestZ = FPMathf.Clamp(localZ, -halfZ, halfZ);
		FP dx = localX - closestX;
		FP dz = localZ - closestZ;
		FP distSq = dx * dx + dz * dz;
		if (distSq > radius * radius)
		{
			return false;
		}
		FP dist = FP.Sqrt(distSq);
		FP eps = FP.EPSLON();
		FPVector2 dir;
		FP pen;
		if (dist <= eps)
		{
			// 圆心落在盒内：沿分离量较小的轴推出
			if (overlapX < overlapZ)
			{
				FP signX = ((localX >= FP.Zero) ? FP.One : (-FP.One));
				dir = new FPVector2(signX, FP.Zero);
				pen = overlapX;
			}
			else
			{
				FP signZ = ((localZ >= FP.Zero) ? FP.One : (-FP.One));
				dir = new FPVector2(FP.Zero, signZ);
				pen = overlapZ;
			}
		}
		else
		{
			// 圆心在盒外：优先沿「最近点 → 圆心」方向
			FP deep = radius - dist;
			if (deep <= overlapX && deep <= overlapZ)
			{
				dir = new FPVector2(dx / dist, dz / dist);
				pen = deep;
			}
			else if (overlapX <= overlapZ)
			{
				FP signX = ((localX >= FP.Zero) ? FP.One : (-FP.One));
				dir = new FPVector2(signX, FP.Zero);
				pen = overlapX;
			}
			else
			{
				FP signZ = ((localZ >= FP.Zero) ? FP.One : (-FP.One));
				dir = new FPVector2(FP.Zero, signZ);
				pen = overlapZ;
			}
		}
		// 局部 → 世界
		normal = new FPVector2(dir.x * cb.Cos - dir.z * cb.Sin, dir.x * cb.Sin + dir.z * cb.Cos);
		depth = pen;
		return true;
	}

	// 圆 vs 圆：距离与半径和比较，圆形接触距离 = 半径和
	private static bool CircleVsCircle(Circle ca, Circle cb, out FPVector2 normal, out FP depth)
	{
		normal = FPVector2.Zero;
		depth = FP.Zero;
		FPVector2 delta = cb.pos - ca.pos;
		FP radiusSum = ca.Radius + cb.Radius;
		FP dist = delta.Magnitude();
		if (dist > radiusSum)
		{
			return false;
		}
		if (dist <= FP.EPSLON())
		{
			Debug.LogWarning("CircleVsCircle: 两个圆心重合，无法计算碰撞法线和穿透深度！" + ca.pos.ToVecter2().ToString() + "-------" + cb.pos.ToVecter2().ToString());
			normal = new FPVector2(FP.One, FP.Zero);
			depth = radiusSum;
			return true;
		}
		normal = new FPVector2(delta.x / dist, delta.z / dist);
		depth = radiusSum - dist;
		return true;
	}
}
