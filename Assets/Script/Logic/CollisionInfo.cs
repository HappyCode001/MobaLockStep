// 职责：碰撞信息结构（法线/深度/双方）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补字段中文注释（结构与字段名未动）
public struct CollisionInfo
{
	// 注意：字段名叫 T，实际类型是碰撞对象 Body（原作者命名，保留）
	public Body T;

	// 碰撞法线（指向把两者推开的方向）
	public FPVector2 Normal;

	// 穿透深度（正值）
	public FP Penetration;
}
