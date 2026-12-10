// 职责：矩形碰撞形状（方向由 body.angle 决定）
using System;

public class Box : Shape
{
	// 半长（x/z 两个方向）
	public FPVector2 HalfExtents;

	// 朝向的正弦预存值（构造时算好，之后不再更新）
	public FP Sin;

	// 朝向的余弦预存值（构造时算好，之后不再更新）
	public FP Cos;

	// 盒中心（构造时拷贝，不跟随 body）
	public FPVector2 pos;

	// 朝向（单位「度」）
	public FP rot;

	// 注意：rot 按「度」直接交给 FPMathf.Sin/Cos（等于当弧度用），与 Circle.GetDirect 的单位约定不一致，保持原样
	public Box(FPVector2 halfExtents, FP angle, FPVector2 pos)
	{
		rot = angle;
		Sin = FPMathf.Sin(rot);
		Cos = FPMathf.Cos(rot);
		this.pos = pos;
		HalfExtents = halfExtents;
	}

	// 未实现，调用会抛 NotImplementedException
	public override FPVector2 GetDirect()
	{
		throw new NotImplementedException();
	}

	// 未实现，调用会抛 NotImplementedException
	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
