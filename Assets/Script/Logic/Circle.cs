// 职责：圆形碰撞形状（GetDirect 返回朝向单位向量，度制）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补成员中文注释（GetDirect 的度制语义与实现未动）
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

	// 注意：未实现——圆没有朝向意义上的旋转，调用会抛 NotImplementedException（既有行为，保留）
	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
