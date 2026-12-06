// 职责：单帧输入结构（本地单机路径用）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补字段中文注释，字段名/类型/声明顺序原样保留（序列化与单机路径依赖）
public struct inputAction
{
	// 前进轴（-0.5 / 0 / 0.5）
	public float vertical;

	// 右移轴（-0.5 / 0 / 0.5）
	public float horizontal;

	// 鼠标横向旋转量
	public float rotation;

	// 本帧普攻
	public bool attack;

	// 本帧技能
	public bool Skill_1;

	// ★ [新增] 2026-12-07：技能 2 / 技能 3（Skill_1 仍是「下一个技能」循环语义）
	public bool Skill_2;

	public bool Skill_3;

	// 空白帧（无方向、无普攻）
	public bool isBlank;
}
