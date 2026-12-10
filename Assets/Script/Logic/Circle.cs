// 职责：圆形碰撞形状（GetDirect 返回朝向单位向量，度制）
using System;

public class Circle : Shape
{
	// 归属的物理体：pos/rot 实时取自它，不缓存
	public Body b;

	// 半径
	public FP Radius;

	// 圆心（实时读 body.position）
	public FPVector2 pos => b.position;

	// 朝向（实时读 body.angle，单位「度」）
	public FP rot => b.angle;

	// 绑定物理体与半径
	public Circle(Body b, FP radius)
	{
		this.b = b;
		Radius = radius;
	}

	// 朝向单位向量：Unity yaw 约定，0 度 = +Z，返回 (sin, cos)
	public override FPVector2 GetDirect()
	{
		return new FPVector2(FPMathf.Sin(rot), FPMathf.Cos(rot));
	}

	// 未实现——圆没有朝向意义上的旋转，调用会抛 NotImplementedException
	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
