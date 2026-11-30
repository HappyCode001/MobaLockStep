// 职责：碰撞形状基类（Circle/Box）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
public abstract class Shape
{
	public abstract FPVector2 GetDirect();

	public abstract void Rotation(FP angle);
}
