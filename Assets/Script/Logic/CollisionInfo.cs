// 职责：碰撞信息结构（法线/深度/双方）
public struct CollisionInfo
{
	// 注意：字段名叫 T，实际类型是碰撞对象 Body（原作者命名，保留）
	public Body T;

	// 碰撞法线（指向把两者推开的方向）
	public FPVector2 Normal;

	// 穿透深度（正值）
	public FP Penetration;
}
