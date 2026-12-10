// 职责：碰撞形状基类（Circle/Box）
public abstract class Shape
{
	// 返回朝向单位向量（Circle 为 (sin, cos)，角度单位为「度」）
	public abstract FPVector2 GetDirect();

	// 旋转到指定角度（度）；两个子类都未实现，调用会抛 NotImplementedException
	public abstract void Rotation(FP angle);
}
