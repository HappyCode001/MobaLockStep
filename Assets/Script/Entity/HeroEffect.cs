// 职责：角色特效播放：按 HeroSkillAsset 的时间轴生成普攻/技能特效（换角色只换技能表 + 挂点表）
using System;
using UnityEngine;

public class HeroEffect : MonoBehaviour
{
	/// <summary>逻辑帧率，与 Hero.LogicFps 一致</summary>
	private const float LogicFps = 15f;

	[Serializable]
	public class AnchorSlot
	{
		/// <summary>key 与技能表里 EffectStep.boneKey 对应（如 e_fire_l）</summary>
		public string key;
		public Transform target;
	}

	[Header("技能表（换角色只换这张）")]
	public HeroSkillAsset asset;

	[Header("挂点表（key 与技能表里的 boneKey 对应）")]
	public AnchorSlot[] anchors;

	[Header("普攻命中特效（命中时触发，不走时间轴）")]
	public GameObject AttackHitPrefab;
	public float AttackHitLife = 0.8f;
	public float AttackHitHeight = 1.15f;

	/// <summary>该角色有几个技能</summary>
	public int SkillCount
	{
		get { return (asset != null && asset.skills != null) ? asset.skills.Length : 0; }
	}

	/// <summary>技能对应的动画片段名，没有返回空</summary>
	public string SkillClip(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.animClip : null;
	}

	/// <summary>技能最少锁帧</summary>
	public int SkillLockFrames(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.lockFrames : 0;
	}

	/// <summary>后续动画段（第一段用 SkillClip，从 t=0 开始；配置 PlayAnimation）</summary>
	public AnimStep[] SkillAnims(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.anims : null;
	}

	/// <summary>位移开始时刻（秒）</summary>
	public float SkillMoveTime(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.moveTime : 0f;
	}

	/// <summary>位移时长（秒，瞬移为 0）</summary>
	public float SkillMoveDuration(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.moveDuration : 0f;
	}

	/// <summary>沿自身逻辑正前方移动的距离（米），0 = 不位移</summary>
	public float SkillMoveDistance(int index)
	{
		SkillDef def = GetSkill(index);
		return (def != null) ? def.moveDistance : 0f;
	}

	/// <summary>普攻刀光（按连招段取表）</summary>
	public void PlayAttack(int combo)
	{
		SkillDef def = GetAttack(combo - 1);
		PlaySteps(def, transform.position);
	}

	/// <summary>普攻命中特效：落在命中点上方 AttackHitHeight 米</summary>
	public void PlayAttackHit(Vector3 hitPosition)
	{
		if (AttackHitPrefab == null)
		{
			return;
		}
		Spawn(AttackHitPrefab, hitPosition + Vector3.up * AttackHitHeight, transform.rotation, AttackHitLife);
	}

	/// <summary>技能（按索引取表）</summary>
	public void PlaySkill(int index, Vector3 targetPoint)
	{
		PlaySteps(GetSkill(index), targetPoint);
	}

	private SkillDef GetAttack(int index)
	{
		if (asset == null || asset.attacks == null || index < 0 || index >= asset.attacks.Length)
		{
			return null;
		}
		return asset.attacks[index];
	}

	private SkillDef GetSkill(int index)
	{
		if (asset == null || asset.skills == null || index < 0 || index >= asset.skills.Length)
		{
			return null;
		}
		return asset.skills[index];
	}

	/// <summary>按步骤的 time 逐个排帧生成</summary>
	private void PlaySteps(SkillDef def, Vector3 targetPoint)
	{
		if (def == null || def.effects == null || def.effects.Length == 0)
		{
			return;
		}
		TimerManager timer = TimerManager.Instance;
		if (timer == null)
		{
			return;
		}
		foreach (EffectStep step in def.effects)
		{
			EffectStep captured = step;
			timer.SetFrameTimer(Frames(captured.time), () => SpawnStep(captured, targetPoint));
		}
	}

	private void SpawnStep(EffectStep step, Vector3 targetPoint)
	{
		if (step == null || step.prefab == null)
		{
			return;
		}
		// Bone / Self 都是挂成子物体，跟着角色走
		if (step.anchor == EffectAnchor.Bone || step.anchor == EffectAnchor.Self)
		{
			Transform anchor = (step.anchor == EffectAnchor.Bone) ? FindAnchor(step.boneKey) : transform;
			if (anchor == null)
			{
				return;
			}
			GameObject attached = Instantiate(step.prefab, anchor, false);
			attached.transform.localPosition = step.offset;
			attached.transform.localRotation = Quaternion.Euler(step.euler);
			Destroy(attached, step.life);
			return;
		}
		Quaternion rotation = transform.rotation * Quaternion.Euler(step.euler);
		Vector3 position = (step.anchor == EffectAnchor.TargetPoint) ? targetPoint : transform.position;
		Spawn(step.prefab, position + rotation * step.offset, rotation, step.life);
	}

	/// <summary>在指定位置生成特效（不跟随），life 秒后销毁</summary>
	private void Spawn(GameObject prefab, Vector3 position, Quaternion rotation, float life)
	{
		if (prefab == null)
		{
			return;
		}
		Destroy(Instantiate(prefab, position, rotation), life);
	}

	/// <summary>按 key 找挂点，找不到返回 null（该步骤跳过）</summary>
	private Transform FindAnchor(string key)
	{
		if (anchors == null || string.IsNullOrEmpty(key))
		{
			return null;
		}
		foreach (AnchorSlot slot in anchors)
		{
			if (slot != null && slot.key == key)
			{
				return slot.target;
			}
		}
		return null;
	}

	/// <summary>秒 → 逻辑帧</summary>
	private static int Frames(float seconds)
	{
		return Mathf.Max(0, Mathf.RoundToInt(seconds * LogicFps));
	}
}
