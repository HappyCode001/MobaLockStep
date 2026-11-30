// 职责：碰撞信息结构（法线/深度/双方）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
public struct CollisionInfo
{
	public Body T;

	public FPVector2 Normal;

	public FP Penetration;
}
