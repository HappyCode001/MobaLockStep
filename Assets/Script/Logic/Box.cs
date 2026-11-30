// 职责：矩形碰撞形状（方向由 body.angle 决定）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补成员中文注释（构造参数与角度处理保持原样）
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

	// 注意：历史缺陷——rot 按「度」直接交给 FPMathf.Sin/Cos（等于当弧度用），
	// 与 Circle.GetDirect 的单位约定不一致；本次纯优化不修，保持原样。
	public Box(FPVector2 halfExtents, FP angle, FPVector2 pos)
	{
		rot = angle;
		Sin = FPMathf.Sin(rot);
		Cos = FPMathf.Cos(rot);
		this.pos = pos;
		HalfExtents = halfExtents;
	}

	// 注意：未实现，调用会抛 NotImplementedException（既有行为，保留）
	public override FPVector2 GetDirect()
	{
		throw new NotImplementedException();
	}

	// 注意：未实现，调用会抛 NotImplementedException（既有行为，保留）
	public override void Rotation(FP angle)
	{
		throw new NotImplementedException();
	}
}
