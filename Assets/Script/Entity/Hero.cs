// 职责：英雄：输入 Apply、动画、血条、普攻/技能、渲染平滑
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：body 改到 Awake 创建（追帧可能在同一帧就 Apply）、两条 Apply 合并、
//         逻辑帧路径上的空引用全部兜住、去掉多余的 ((Component)this) 转型与未使用变量
using System;
using System.Collections.Generic;
using UnityEngine;
using Object = UnityEngine.Object;

public class Hero : SyncObject
{
	[Header("基础")]
	[SerializeField]
	private Vector2 BodyPos;

	public HPbar HPSlider;

	[Header("属性")]
	public int HP = 100;

	public int ATKValue = 10;

	public int ATKCD = 0;

	public int ATKcount = 8;

	public Body body;

	public AnimatorContror animatorContror;

	[SerializeField]
	private bool isDead = false;

	public int comboCount = 1;

	public int comboCooldown = 0;

	[SerializeField]
	private float ModelYawOffset = 0f;

	[Header("渲染平滑（只影响表现，不写回 body）")]
	[SerializeField]
	private float RenderSmoothTime = 0.066f;

	private Vector3 renderPos;

	private float renderYaw;

	private bool renderReady;

	private bool bodyRegistered;

	[Header("普攻范围显示")]
	[SerializeField]
	private bool DrawAttackRange = true;

	[SerializeField]
	private Color AttackRangeColor = new Color(1f, 0.4f, 0.1f, 1f);

	// ◇ [优化] 与 Body.Attack 里的检测扇形保持一致（半径 5、总角 120° = 半角 60°）
	private const float AttackRangeRadius = 5f;

	private const float AttackRangeHalfAngle = 60f;

	// ◇ [优化] 出招节奏常量：命中判定延迟 / 连招冷却（原先是散在代码里的 4 / 20）
	private const int ComboCooldownFrames = 20;

	private const int HitCheckDelayFrames = 4;

	private bool missingVisualWarned;

	private HashSet<string> animParams;

	public int ComboCount
	{
		get
		{
			return comboCount;
		}
		set
		{
			comboCount = value;
			if (comboCount > 3)
			{
				comboCount = 1;
			}
		}
	}

	public int ComboCooldown
	{
		get
		{
			return comboCooldown;
		}
		set
		{
			comboCooldown = value;
			if (comboCooldown < 0)
			{
				comboCooldown = 0;
			}
		}
	}

	private bool HasAnimator => animatorContror != null && animatorContror.animator != null;

	// ★ [修复] body 原来在 Start 里才创建，但 InitHero 之后同一帧就可能回放到帧（ResolvingPakege
	// 一次处理 32 条），那时 body 还是 null → Apply 直接 NRE、整批报文被吞。改成 Awake 就建。
	private void Awake()
	{
		EnsureBody();
		RegisterBody();
	}

	private void Start()
	{
		HPSlider = GetComponent<HPbar>();
		animatorContror = GetComponent<AnimatorContror>();
		EnsureBody();
		RegisterBody();
		SnapRender();
		DelegeteList dl = DelegeteList.Instant;
		if (dl != null)
		{
			dl.CDCount += OnLogicTick;
		}
	}

	/// <summary>保证 body 存在（追帧/本地测试可能在 Start 之前就 Apply）</summary>
	public Body EnsureBody()
	{
		if (body == null)
		{
			body = new Body(BodyPos.x, BodyPos.y, 0f, 1f, this);
			bodyRegistered = false;
		}
		return body;
	}

	/// <summary>把 body 登记到物理世界（PhysicsWorld 还不存在时留到下一次 Update 再登记）</summary>
	private void RegisterBody()
	{
		if (bodyRegistered || body == null)
		{
			return;
		}
		GameManeger gm = GameManeger.Instance;
		if (gm == null || gm.PhysicsWorld == null)
		{
			return;
		}
		gm.PhysicsWorld.AddBody(body);
		bodyRegistered = true;
	}

	/// <summary>每个逻辑帧被 PhysicsWorld.Step() 调用一次：减 CD、复位连招</summary>
	private void OnLogicTick()
	{
		if (ATKCD > 0)
		{
			ATKCD--;
		}
		if (ComboCooldown > 0)
		{
			ComboCooldown--;
		}
		if (ComboCooldown == 0)
		{
			comboCount = 1;
		}
	}

	private void Update()
	{
		if (body == null)
		{
			return;
		}
		RegisterBody();
		if (!renderReady)
		{
			SnapRender();
			return;
		}
		float deltaTime = Time.deltaTime;
		float num = 1f - Mathf.Exp((0f - deltaTime) / Mathf.Max(0.0001f, RenderSmoothTime));
		renderPos = Vector3.Lerp(renderPos, body.position.ToVecter3(), num);
		transform.position = renderPos;
		renderYaw = Mathf.LerpAngle(renderYaw, body.angle.ToFloat() + ModelYawOffset, num);
		transform.eulerAngles = new Vector3(0f, renderYaw, 0f);
		if (DrawAttackRange)
		{
			DrawAttackSector();
		}
	}

	public void SnapRender()
	{
		if (body == null)
		{
			return;
		}
		renderPos = body.position.ToVecter3();
		renderYaw = body.angle.ToFloat() + ModelYawOffset;
		renderReady = true;
		transform.position = renderPos;
		transform.eulerAngles = new Vector3(0f, renderYaw, 0f);
	}

	/// <summary>编辑器里画普攻扇形（方向取 body.angle；Release 版本不可见）</summary>
	private void DrawAttackSector()
	{
		if (body == null)
		{
			return;
		}
		Vector3 origin = transform.position + Vector3.up * 0.08f;
		float angle = body.angle.ToFloat();
		Vector3 forward = new Vector3(Mathf.Sin(angle * Mathf.Deg2Rad), 0f, Mathf.Cos(angle * Mathf.Deg2Rad));
		Vector3 tip = origin + Quaternion.Euler(0f, -AttackRangeHalfAngle, 0f) * forward * AttackRangeRadius;
		Debug.DrawLine(origin, tip, AttackRangeColor);
		for (int i = 1; i <= 24; i++)
		{
			Vector3 next = origin + Quaternion.Euler(0f, -AttackRangeHalfAngle + AttackRangeHalfAngle * 2f * (float)i / 24f, 0f) * forward * AttackRangeRadius;
			Debug.DrawLine(tip, next, AttackRangeColor);
			tip = next;
		}
		Debug.DrawLine(origin, tip, AttackRangeColor);
	}

	private bool HasParam(string paramName)
	{
		if (!HasAnimator)
		{
			return false;
		}
		if (animParams == null)
		{
			animParams = new HashSet<string>();
			AnimatorControllerParameter[] parameters = animatorContror.animator.parameters;
			foreach (AnimatorControllerParameter parameter in parameters)
			{
				animParams.Add(parameter.name);
			}
		}
		return animParams.Contains(paramName);
	}

	private void WarnMissingVisual(string what)
	{
		if (!missingVisualWarned)
		{
			missingVisualWarned = true;
			Debug.LogWarning($"[表现] {name}：{what} 不存在（缺 AnimatorContror / Animator，或控制器还没配这个参数），已跳过动画；逻辑帧不受影响。", this);
		}
	}

	private void SetRunAnim(bool run)
	{
		if (!HasParam("run"))
		{
			WarnMissingVisual("参数 run");
		}
		else
		{
			animatorContror.animator.SetBool("run", run);
		}
	}

	private void PlayAttackAnim(int combo)
	{
		if (!HasParam("a1"))
		{
			WarnMissingVisual("参数 a1/a2/a3");
		}
		else
		{
			animatorContror.ATKPlay(combo);
		}
	}

	private void PlaySkillAnim()
	{
		if (!HasParam("skill1"))
		{
			WarnMissingVisual("参数 skill1");
		}
		else
		{
			animatorContror.animator.SetTrigger("skill1");
		}
	}

	/// <summary>本地单机路径（inputAction：移动量已含 0.5 的档位，再乘 2）</summary>
	public void Apply(inputAction input)
	{
		ApplyCore(input.horizontal, input.vertical, input.attack, input.Skill_1, 2f);
	}

	/// <summary>联机路径（HeroPosition：服务端原样带回客户端采样的移动量，不再放大）</summary>
	public void Apply(HeroPosition input)
	{
		ApplyCore(input.Horizental, input.Vertical, input.Attack, input.Skill, 1f);
	}

	/// <summary>
	/// 两条 Apply 的公共逻辑（保持与反编译版本逐字等价）：
	/// 普攻优先于移动；ATKCD 期间不吃移动输入；移动才转向 + 播 run。
	/// </summary>
	private void ApplyCore(float horizontal, float vertical, bool attack, bool skill, float speedScale)
	{
		Body b = EnsureBody();
		FP scale = FP.FromFloat(speedScale);
		b.speed.x = FP.FromFloat(horizontal) * scale;
		b.speed.z = FP.FromFloat(vertical) * scale;

		bool attacking = ATKCD > 0;
		bool startAttack = ATKCD == 0 && attack;
		bool moving = (horizontal != 0f || vertical != 0f) && !attacking && !startAttack;

		if (attacking || startAttack)
		{
			b.speed = FPVector2.Zero;
		}
		if (moving)
		{
			b.angle = FP.FromFloat((float)Math.Atan2(horizontal, vertical) * 57.29578f);
		}
		SetRunAnim(moving);

		if (startAttack)
		{
			StartAttack();
		}
		if (skill)
		{
			PlaySkillAnim();
			GameManeger gm = GameManeger.Instance;
			if (gm != null && gm.PhysicsWorld != null)
			{
				b.Skill_Over(gm.PhysicsWorld.bodies);
			}
		}
	}

	/// <summary>出招：连招计数 + 动画 + 第 4 帧判定 + 进 CD</summary>
	private void StartAttack()
	{
		if (ComboCooldown == 0)
		{
			PlayAttackAnim(ComboCount);
		}
		else
		{
			ComboCount++;
			PlayAttackAnim(ComboCount);
		}

		TimerManager timer = TimerManager.Instance;
		if (timer != null)
		{
			timer.SetFrameTimer(HitCheckDelayFrames, () =>
			{
				GameManeger gm = GameManeger.Instance;
				if (gm != null && gm.PhysicsWorld != null)
				{
					body.Attack(gm.PhysicsWorld.bodies);
				}
			});
		}
		else
		{
			// ★ [修复] 场景里没有 TimerManager 时不要让逻辑帧抛异常（只是没有伤害判定）
			WarnMissingVisual("TimerManager");
		}

		ComboCooldown = ComboCooldownFrames;
		ATKCD = ATKcount;
	}

	public override void TakeDamage(int damage)
	{
		HP -= damage;
		if (HP <= 0 && !isDead)
		{
			if (HasParam("Death"))
			{
				animatorContror.animator.SetTrigger("Death");
			}
			isDead = true;
		}
		if (HPSlider != null)
		{
			HPSlider.SetHP(HP);
		}
	}

	private void OnDrawGizmos()
	{
		Vector3 val = transform.position + Vector3.forward * 3f;
		Gizmos.color = Color.yellow;
		Gizmos.DrawWireCube(val, new Vector3(4f, 0f, 8f));
	}
}
