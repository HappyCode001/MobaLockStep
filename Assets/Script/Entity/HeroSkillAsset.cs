// 职责：角色技能表（ScriptableObject）：技能 → 特效步骤列表；换角色只换这张表，不改代码
using System;
using UnityEngine;

/// <summary>特效挂在哪里</summary>
public enum EffectAnchor
{
	/// <summary>角色本体位置（世界坐标生成，不跟随）</summary>
	Body,
	/// <summary>技能目标点</summary>
	TargetPoint,
	/// <summary>角色身上某个挂点（按 boneKey 查 HeroEffect.anchors）</summary>
	Bone,
	/// <summary>挂到角色根节点，跟着角色走</summary>
	Self
}

[Serializable]
public class EffectStep
{
	/// <summary>相对技能开始的秒数</summary>
	public float time;
	public GameObject prefab;
	/// <summary>存活时长（秒）</summary>
	public float life = 1f;
	public EffectAnchor anchor = EffectAnchor.Body;
	/// <summary>anchor == Bone 时查挂点表用的 key</summary>
	public string boneKey;
	public Vector3 offset;
	public Vector3 euler;
}

[Serializable]
public class AnimStep
{
	/// <summary>相对技能开始的秒数</summary>
	public float time;
	/// <summary>动画片段名</summary>
	public string clip;
}

[Serializable]
public class SkillDef
{
	/// <summary>第一段动画片段名（配置 mAnimateName），从 t=0 开始</summary>
	public string animClip = "cast";
	/// <summary>后续动画段（配置 PlayAnimation），按 time 排帧播放</summary>
	public AnimStep[] anims;
	/// <summary>最少锁帧（配置 mWaitTimeFinish 换算）</summary>
	public int lockFrames = 8;
	/// <summary>位移开始时刻（秒）</summary>
	public float moveTime;
	/// <summary>位移时长（秒，瞬移填 0）</summary>
	public float moveDuration;
	/// <summary>沿自身逻辑正前方移动的距离（米），0 = 不位移</summary>
	public float moveDistance;
	public EffectStep[] effects;
}

[CreateAssetMenu(menuName = "MOBA/角色技能表", fileName = "HeroSkillAsset")]
public class HeroSkillAsset : ScriptableObject
{
	/// <summary>普攻连招（1/2/3 段），长度 1~3</summary>
	public SkillDef[] attacks;

	/// <summary>技能，长度任意</summary>
	public SkillDef[] skills;
}
