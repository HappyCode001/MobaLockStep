// 职责：矩形碰撞形状（方向由 body.angle 决定）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;

public class Box : Shape
{
	public FPVector2 HalfExtents;

	public FP Sin;

	public FP Cos;

	public FPVector2 pos;

	public FP rot;

	public Box(FPVector2 halfExtents, FP angle, FPVector2 pos)
	{
		rot = angle;
		Sin = FPMathf.Sin(rot);
		Cos = FPMathf.Cos(rot);
		this.pos = pos;
		HalfExtents = halfExtents;
	}

	public override FPVector2 GetDirect()
	{
		throw new NotImplementedException();
	}

	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
