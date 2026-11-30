// 职责：圆形碰撞形状（GetDirect 返回朝向单位向量，度制）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;

public class Circle : Shape
{
	public Body b;

	public FP Radius;

	public FPVector2 pos => b.position;

	public FP rot => b.angle;

	public Circle(Body b, FP radius)
	{
		this.b = b;
		Radius = radius;
	}

	public override FPVector2 GetDirect()
	{
		return new FPVector2(FPMathf.Sin(rot), FPMathf.Cos(rot));
	}

	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
