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

	[Header("普攻范围显示")]
	[SerializeField]
	private bool DrawAttackRange = true;

	[SerializeField]
	private Color AttackRangeColor = new Color(1f, 0.4f, 0.1f, 1f);

	private const float AttackRangeRadius = 5f;

	private const float AttackRangeHalfAngle = 60f;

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
			if (ComboCooldown < 0)
			{
				comboCooldown = 0;
			}
		}
	}

	private bool HasAnimator => (Object)(object)animatorContror != (Object)null && (Object)(object)animatorContror.animator != (Object)null;

	private void Start()
	{
		HPSlider = ((Component)this).GetComponent<HPbar>();
		animatorContror = ((Component)this).GetComponent<AnimatorContror>();
		body = new Body(BodyPos.x, BodyPos.y, 0f, 1f, this);
		SnapRender();
		GameManeger.Instance.PhysicsWorld.AddBody(body);
		DelegeteList instant = DelegeteList.Instant;
		instant.CDCount = (Action)Delegate.Combine(instant.CDCount, (Action)(() =>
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
		}));
	}

	private void Update()
	{
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_007b: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c5: Unknown result type (might be due to invalid IL or missing references)
		if (body == null)
		{
			return;
		}
		if (!renderReady)
		{
			SnapRender();
			return;
		}
		float deltaTime = Time.deltaTime;
		float num = 1f - Mathf.Exp((0f - deltaTime) / Mathf.Max(0.0001f, RenderSmoothTime));
		renderPos = Vector3.Lerp(renderPos, body.position.ToVecter3(), num);
		((Component)this).transform.position = renderPos;
		renderYaw = Mathf.LerpAngle(renderYaw, body.angle.ToFloat() + ModelYawOffset, num);
		((Component)this).transform.eulerAngles = new Vector3(0f, renderYaw, 0f);
		if (DrawAttackRange)
		{
			DrawAttackSector();
		}
	}

	private void LateUpdate()
	{
	}

	public void SnapRender()
	{
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0051: Unknown result type (might be due to invalid IL or missing references)
		//IL_0072: Unknown result type (might be due to invalid IL or missing references)
		if (body != null)
		{
			renderPos = body.position.ToVecter3();
			renderYaw = body.angle.ToFloat() + ModelYawOffset;
			renderReady = true;
			((Component)this).transform.position = renderPos;
			((Component)this).transform.eulerAngles = new Vector3(0f, renderYaw, 0f);
		}
	}

	private void DrawAttackSector()
	{
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		//IL_0070: Unknown result type (might be due to invalid IL or missing references)
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Unknown result type (might be due to invalid IL or missing references)
		//IL_0090: Unknown result type (might be due to invalid IL or missing references)
		//IL_0095: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_009d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cd: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_010d: Unknown result type (might be due to invalid IL or missing references)
		//IL_010e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0111: Unknown result type (might be due to invalid IL or missing references)
		if (body != null)
		{
			Vector3 val = ((Component)this).transform.position + Vector3.up * 0.08f;
			float num = body.angle.ToFloat();
			Vector3 val2 = new Vector3(Mathf.Sin(num * (MathF.PI / 180f)), 0f, Mathf.Cos(num * (MathF.PI / 180f)));
			float num2 = 5f;
			Vector3 val3 = val + Quaternion.Euler(0f, -60f, 0f) * val2 * 5f;
			Debug.DrawLine(val, val3, AttackRangeColor);
			for (int i = 1; i <= 24; i++)
			{
				Vector3 val4 = val + Quaternion.Euler(0f, -60f + num2 * (float)i, 0f) * val2 * 5f;
				Debug.DrawLine(val3, val4, AttackRangeColor);
				val3 = val4;
			}
			Debug.DrawLine(val, val3, AttackRangeColor);
		}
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
			foreach (AnimatorControllerParameter val in parameters)
			{
				animParams.Add(val.name);
			}
		}
		return animParams.Contains(paramName);
	}

	private void WarnMissingVisual(string what)
	{
		if (!missingVisualWarned)
		{
			missingVisualWarned = true;
			Debug.LogWarning((object)("[表现] " + ((Object)this).name + "：" + what + " 不存在（缺 AnimatorContror / Animator，或控制器还没配这个参数），已跳过动画；逻辑帧不受影响。"), (Object)(object)this);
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

	public void Apply(inputAction input)
	{
		body.speed.x = FP.FromFloat(input.horizontal) * FP.FromFloat(2f);
		body.speed.z = FP.FromFloat(input.vertical) * FP.FromFloat(2f);
		bool flag = ATKCD > 0;
		bool flag2 = ATKCD == 0 && input.attack;
		bool flag3 = (input.horizontal != 0f || input.vertical != 0f) && !flag && !flag2;
		if (flag | flag2)
		{
			body.speed = FPVector2.Zero;
		}
		if (flag3)
		{
			body.angle = FP.FromFloat((float)Math.Atan2(input.horizontal, input.vertical) * 57.29578f);
		}
		SetRunAnim(flag3);
		if (flag2)
		{
			if (ComboCooldown == 0)
			{
				PlayAttackAnim(ComboCount);
				body.speed = new FPVector2(0f, 0f);
				TimerManager.Instance.SetFrameTimer(4, () =>
				{
					List<Body> list = body.Attack(GameManeger.Instance.PhysicsWorld.bodies);
				});
				ComboCooldown = 20;
			}
			else
			{
				ComboCount++;
				PlayAttackAnim(ComboCount);
				TimerManager.Instance.SetFrameTimer(4, () =>
				{
					body.Attack(GameManeger.Instance.PhysicsWorld.bodies);
				});
				ComboCooldown = 20;
			}
			ATKCD = ATKcount;
		}
		if (input.Skill_1)
		{
			PlaySkillAnim();
			body.Skill_Over(GameManeger.Instance.PhysicsWorld.bodies);
		}
	}

	public void Apply(HeroPosition input)
	{
		body.speed.x = FP.FromFloat(input.Horizental);
		body.speed.z = FP.FromFloat(input.Vertical);
		bool flag = ATKCD > 0;
		bool flag2 = ATKCD == 0 && input.Attack;
		bool flag3 = (input.Horizental != 0f || input.Vertical != 0f) && !flag && !flag2;
		if (flag | flag2)
		{
			body.speed = FPVector2.Zero;
		}
		if (flag3)
		{
			body.angle = FP.FromFloat((float)Math.Atan2(input.Horizental, input.Vertical) * 57.29578f);
		}
		SetRunAnim(flag3);
		if (flag2)
		{
			if (ComboCooldown == 0)
			{
				PlayAttackAnim(ComboCount);
				TimerManager.Instance.SetFrameTimer(4, () =>
				{
					List<Body> list = body.Attack(GameManeger.Instance.PhysicsWorld.bodies);
				});
				ComboCooldown = 20;
			}
			else
			{
				ComboCount++;
				PlayAttackAnim(ComboCount);
				TimerManager.Instance.SetFrameTimer(4, () =>
				{
					body.Attack(GameManeger.Instance.PhysicsWorld.bodies);
				});
				ComboCooldown = 20;
			}
			ATKCD = ATKcount;
		}
		if (input.Skill)
		{
			PlaySkillAnim();
			body.Skill_Over(GameManeger.Instance.PhysicsWorld.bodies);
		}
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
		if ((Object)(object)HPSlider != (Object)null)
		{
			HPSlider.SetHP(HP);
		}
	}

	private void OnDrawGizmos()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_003c: Unknown result type (might be due to invalid IL or missing references)
		Vector3 val = ((Component)this).transform.position + Vector3.forward * 3f;
		Gizmos.color = Color.yellow;
		Gizmos.DrawWireCube(val, new Vector3(4f, 0f, 8f));
	}

	public Hero()
	{
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
	}
}
