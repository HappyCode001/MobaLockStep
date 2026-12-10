// 职责：单帧输入结构（本地单机路径用）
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

	// 本帧技能 2 / 技能 3（与按键一对一）
	public bool Skill_2;

	public bool Skill_3;

	// 空白帧（无方向、无普攻）
	public bool isBlank;
}
