// 职责：Animation 访问器：缓存 Animation 引用，按片段名播放（Legacy Animation）
// ★ [变更] 2026-12-06：动画系统由 Animator 换成 Animation；片段名做成字段，可在 Inspector 里填
using UnityEngine;

public class AnimatorContror : MonoBehaviour
{
	/// <summary>模型上的 Animation（Awake 时从子物体缓存）</summary>
	public Animation animation;

	[Header("片段名（按自己的资源填）")]
	public string IdleClip = "idle01";
	public string RunClip = "run";
	public string[] AttackClips = { "attack01", "attack02", "attack03" };
	public string DeathClip = "death01";

	/// <summary>当前是跑还是站（null = 还没播过）</summary>
	private bool? lastRun;

	private void Awake()
	{
		animation = GetComponentInChildren<Animation>();
	}

	private void Start()
	{
		if (animation != null)
		{
			animation.playAutomatically = false;
		}
	}

	private void Update()
	{
		// 攻击/技能/死亡是一次性片段，播完回到待机（idle/run 是循环的，不会走到这里）
		if (animation == null || animation.isPlaying)
		{
			return;
		}
		PlayState(lastRun == true);
	}

	/// <summary>跑 / 站切换（状态没变就不打断正在播的动画）</summary>
	public void SetRun(bool run)
	{
		if (lastRun == run)
		{
			return;
		}
		lastRun = run;
		PlayState(run);
	}

	/// <summary>按连击段数播普攻（1/2/3 → AttackClips[0..2]）</summary>
	public void ATKPlay(int combo)
	{
		Play(AttackClipName(combo));
	}

	/// <summary>播指定名字的技能片段（三个技能各有自己的剪辑名）</summary>
	public void SkillPlay(string clipName)
	{
		Play(clipName);
	}

	/// <summary>播死亡片段</summary>
	public void DeathPlay()
	{
		Play(DeathClip);
	}

	/// <summary>普攻片段长度（秒），没有返回 0</summary>
	public float GetAttackClipLength(int combo)
	{
		return GetClipLength(AttackClipName(combo));
	}

	/// <summary>片段长度（秒），没有返回 0</summary>
	public float GetClipLength(string clipName)
	{
		AnimationClip clip = GetClip(clipName);
		return (clip != null) ? clip.length : 0f;
	}

	/// <summary>播片段：重复触发从头播，片段不存在则跳过</summary>
	private void Play(string clipName)
	{
		if (GetClip(clipName) == null)
		{
			return;
		}
		animation.Play(clipName, PlayMode.StopSameLayer);
	}

	/// <summary>跑 / 站之间的淡入淡出</summary>
	private void PlayState(bool run)
	{
		string clipName = run ? RunClip : IdleClip;
		if (GetClip(clipName) == null)
		{
			return;
		}
		animation.CrossFade(clipName, 0.1f);
	}

	private AnimationClip GetClip(string clipName)
	{
		if (animation == null || string.IsNullOrEmpty(clipName))
		{
			return null;
		}
		return animation.GetClip(clipName);
	}

	private string AttackClipName(int combo)
	{
		if (AttackClips == null || AttackClips.Length == 0)
		{
			return null;
		}
		return AttackClips[Mathf.Clamp(combo - 1, 0, AttackClips.Length - 1)];
	}
}
