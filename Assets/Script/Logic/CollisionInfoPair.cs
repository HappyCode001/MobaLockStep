// 职责：碰撞对结构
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
