// 职责：碰撞对结构
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补字段中文注释（结构与字段名未动）
public struct CollisionInfoPair
{
	// 碰撞的一方 A
	public Body A;

	// 碰撞的另一方 B
	public Body B;

	// 碰撞法线（由 A 指向 B）
	public FPVector2 Normal;

	// 穿透深度（正值）
	public FP Penetration;
}
