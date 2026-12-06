// 职责：英雄：输入 Apply、动画、血条、普攻/技能、渲染平滑
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：body 改到 Awake 创建（追帧可能在同一帧就 Apply）、两条 Apply 合并、
//         逻辑帧路径上的空引用全部兜住、去掉多余的 ((Component)this) 转型与未使用变量
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using Object = UnityEngine.Object;

public class Hero : SyncObject
{
	[Header("基础")]
	[SerializeField]
	private Vector2 BodyPos;

	/// <summary>碰撞半径（Body 用；未启动时也能在 Inspector 调）</summary>
	[SerializeField]
	private float BodyRadius = 1f;

	public Image HPbar;

	[Header("属性")]
	public int HP = 100;

	public int ATKValue = 10;

	public int ATKCD = 0;

	public int ATKcount = 8;

	/// <summary>读不到动画片段长度时，攻击/技能锁的兜底秒数（0.8s ≈ 12 逻辑帧）</summary>
	[SerializeField]
	private float FallbackLockSeconds = 0.8f;

	[Header("技能（按 F 依次循环 1 → 2 → 3）")]
	/// <summary>技能2 目标点：本体正前方这么远（米）</summary>
	public float Skill2TargetDistance = 5f;

	public Body body;

	public AnimatorContror animatorContror;

	/// <summary>特效播放组件（与本脚本同一个 GameObject）</summary>
	public HeroEffect effect;

	[SerializeField]
	private bool isDead = false;

	public int comboCount = 1;

	public int comboCooldown = 0;

	/// <summary>待办位移：剩余逻辑帧（0 = 没有待办）</summary>
	public int MoveFrames;

	/// <summary>待办位移终点（逻辑坐标，FP 原始值进快照）</summary>
	public FP MoveEndX;

	public FP MoveEndZ;

	[SerializeField]
	private float ModelYawOffset = 180f;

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

	/// <summary>填充的不透明度（0 = 不可见；0.3~0.45 观感比较合适）。</summary>
	[Range(0f, 1f)]
	[SerializeField]
	private float AttackRangeAlpha = 0.35f;

	/// <summary>外圈描边的不透明度（要比填充更明显，默认接近不透明）。</summary>
	[Range(0f, 1f)]
	[SerializeField]
	private float AttackRangeLineAlpha = 0.95f;

	/// <summary>按住这个键才显示范围（默认空格 = 普攻键）。</summary>
	[SerializeField]
	private KeyCode AttackRangeKey = KeyCode.Space;

	// ★ [新增] 2026-12-02：范围渲染对象（几何固定，每帧只改位置/朝向，见 AttackRangeMesh.cs）
	private AttackRangeMesh rangeMesh;

	// ★ [变更] 2026-12-02：普攻范围改成「整圆」（原来 60° 半角 = 120° 扇形）。
	// 注意：Body.Attack 的判定仍然是身前 120°（ATTACK_FOV_ANGLE），视觉比实际判定大，
	// 背后方向打不到但看着像能打到 —— 要统一请确认是否改判定。
	private const float AttackRangeHalfAngle = 180f;

	// 半径与判定一致（Body.ATTACK_RADIUS = 5、Body.Attack 用同一个值）
	private const float AttackRangeRadius = 5f;

	// ◇ [优化] 出招节奏常量：命中判定延迟 / 连招冷却（原先是散在代码里的 4 / 20）
	private const int ComboCooldownFrames = 20;

	private const int HitCheckDelayFrames = 4;

	/// <summary>技能施法锁帧数（复用 ATKCD 通道，8 帧 ≈ 0.53 秒 @15Hz）</summary>
	private const int SkillLockFrames = 8;

	/// <summary>逻辑帧率：把动画秒数换算成逻辑帧</summary>
	private const float LogicFps = 15f;

	/// <summary>「读不到动画长度、用兜底秒数」的告警只打一次</summary>
	private bool warnedClipFallback;

	private bool missingVisualWarned;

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

	private bool HasAnimator => animatorContror != null && animatorContror.animation != null;

	// ★ [修复] body 原来在 Start 里才创建，但 InitHero 之后同一帧就可能回放到帧（ResolvingPakege
	// 一次处理 32 条），那时 body 还是 null → Apply 直接 NRE、整批报文被吞。改成 Awake 就建。
	private void Awake()
	{
		EnsureBody();
		RegisterBody();
	}
	/// <summary>血条横向偏移（像素，按 1080 高缩放）</summary>
	[SerializeField]
	private float HpBarOffsetX = 0f;

	/// <summary>血条纵向偏移（像素，相对头顶锚点，按 1080 高缩放）</summary>
	[SerializeField]
	private float HpBarOffsetY = 12f;

	[SerializeField]
	private Transform hpBarAnchor;

	private GameObject  hp;
	private void Start()
	{
		hp = Instantiate(HPbar).gameObject;

		hp.transform.SetParent(GameManeger.Instance.Canvas.transform);
        animatorContror = GetComponent<AnimatorContror>();
		effect = GetComponent<HeroEffect>();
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
			body = new Body(BodyPos.x, BodyPos.y, 0f, BodyRadius, this);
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

	/// <summary>每个逻辑帧被 PhysicsWorld.Step() 调用一次：减 CD、复位连招、推进待办位移</summary>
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
		if (MoveFrames > 0)
		{
			MoveFrames--;
			if (MoveFrames == 0)
			{
				EndMove();
			}
		}
	}

	/// <summary>位移落地：写回逻辑位置，并补上被位移推迟的技能范围判定</summary>
	private void EndMove()
	{
		MoveFrames = 0;
		body.position.x = MoveEndX;
		body.position.z = MoveEndZ;
		SkillOver();
	}

	/// <summary>技能范围判定：身前盒子 + 沿施法者朝向推开命中体</summary>
	private void SkillOver()
	{
		GameManeger gm = GameManeger.Instance;
		if (gm != null && gm.PhysicsWorld != null)
		{
			body.Skill_Over(gm.PhysicsWorld.bodies);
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
		// ★ [变更] 2026-12-02：按住攻击键显示范围，且**只显示本机控制的英雄**。
		// 纯表现层：只读键盘/UI 按住状态、不写逻辑状态、不上行，不影响锁步确定性。
		// ★ [新增] 2026-12-07：UI 普攻按钮按住也显示范围（键盘键与按钮任一成立即可）
		bool rangeHeld = Input.GetKey(AttackRangeKey) || AndroidInput.AttackHeld;
		bool showRange = DrawAttackRange && IsLocalHero() && rangeHeld;
		if (showRange)
		{
			DrawAttackSector();
			UpdateRangeMesh();
		}
		else if (rangeMesh != null)
		{
			rangeMesh.SetVisible(false);
		}
	}

	private void LateUpdate()
	{
		Canvas canvas = GameManeger.Instance.Canvas;
		if (body == null || !renderReady || canvas == null)
		{
			return;
		}

		Vector2 barScreen = Camera.main.WorldToScreenPoint(hpBarAnchor.position);
		barScreen += new Vector2(HpBarOffsetX, HpBarOffsetY) * (Screen.height / 1080f);
		Camera uiCamera = canvas.renderMode == RenderMode.ScreenSpaceOverlay ? null : canvas.worldCamera;
		if (RectTransformUtility.ScreenPointToWorldPointInRectangle((RectTransform)canvas.transform, barScreen, uiCamera, out Vector3 barPosition))
		{
			hp.transform.position = barPosition;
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

	/// <summary>
	/// 扇形指示器每帧驱动：懒创建 → 贴地（+2cm 防 z-fighting）→ 朝向取 body.angle。
	/// 位置用 transform.position（渲染位置，跟模型一致），朝向用逻辑角度（跟判定一致）。
	/// </summary>
	private void UpdateRangeMesh()
	{
		if (body == null)
		{
			return;
		}
		if (rangeMesh == null)
		{
			Color fill = AttackRangeColor;
			fill.a = Mathf.Clamp01(AttackRangeAlpha);
			Color line = Color.Lerp(AttackRangeColor, Color.white, 0.35f);
			line.a = Mathf.Clamp01(AttackRangeLineAlpha);
			rangeMesh = AttackRangeMesh.Create("AttackRange_" + name, AttackRangeRadius, AttackRangeHalfAngle, 64, fill, line, gameObject.layer);
		}
		rangeMesh.SetPose(transform.position, body.angle.ToFloat());
		rangeMesh.SetVisible(true);
	}

	/// <summary>
	/// 是不是本机控制的英雄：联机看名字（InitHero 会把英雄名字设成 PlayerID，等于 conv）；
	/// 单机自测看 GameManeger.HostHero；判断不出来时放行（宁可多显示，不要莫名看不见）。
	/// </summary>
	private bool IsLocalHero()
	{
		GameManeger gm = GameManeger.Instance;
		if (gm == null)
		{
			return true;
		}
		if (gm.isLocalTest)
		{
			return gm.HostHero == gameObject;
		}
		KcpClient net = (gm.KcpClient != null) ? gm.KcpClient : KcpClient.Instance;
		if (net == null)
		{
			return true;
		}
		if (!int.TryParse(name, out int playerId))
		{
			return true;   // 名字还不是 PlayerID（还没走 InitHero）
		}
		return playerId == (int)net.conv;
	}

	private void OnDestroy()
	{
		Destroy(hp);
		if (rangeMesh != null)
		{
			rangeMesh.Destroy();
			rangeMesh = null;
		}
		// ★ [修复] 销毁时自己摘回调和 body：原来 InitHero 靠 CDCount = null 一刀清空，
		// 会连小兵的回调一起清掉（小兵 ticking 卡在 true → Hook() 永远挂不回来）
		DelegeteList dl = DelegeteList.Instant;
		if (dl != null)
		{
			dl.CDCount -= OnLogicTick;
		}
		GameManeger gm = GameManeger.Instance;
		if (gm != null && gm.PhysicsWorld != null && body != null)
		{
			gm.PhysicsWorld.bodies.Remove(body);
		}
	}

	private void WarnMissingVisual(string what)
	{
		if (!missingVisualWarned)
		{
			missingVisualWarned = true;
			Debug.LogWarning($"[表现] {name}：{what} 不存在（缺 AnimationContror / Animation，或片段名没填对），已跳过动画；逻辑帧不受影响。", this);
		}
	}

	private void SetRunAnim(bool run)
	{
		if (!HasAnimator)
		{
			WarnMissingVisual("Animation 组件");
			return;
		}
		animatorContror.SetRun(run);
	}

	private void PlayAttackAnim(int combo)
	{
		if (!HasAnimator)
		{
			WarnMissingVisual("Animation 组件");
			return;
		}
		animatorContror.ATKPlay(combo);
	}

	/// <summary>当前轮到第几个技能（按 F 依次循环，个数由技能表决定）</summary>
	private int skillIndex;

	/// <summary>
	/// 技能：切段 → 播动画 → 范围伤害 → 交给 HeroEffect 放特效 → 锁到片段播完。
	/// forcedIndex：0 = 按 F 的循环语义取下一个；1/2/3 = 固定放第 N 个技能。
	/// </summary>
	private void StartSkill(int forcedIndex = 0)
	{
		int count = (effect != null) ? effect.SkillCount : 0;
		if (count <= 0)
		{
			return;
		}
		// 技能表里只有 N 段时，按 3 号按钮也不能越界
		skillIndex = (forcedIndex > 0) ? Mathf.Clamp(forcedIndex, 1, count) : skillIndex % count + 1;
		int index = skillIndex - 1;

		string clip = effect.SkillClip(index);
		if (HasAnimator)
		{
			animatorContror.SkillPlay(clip);
		}
		else
		{
			WarnMissingVisual("Animation 组件");
		}

		// 配置 PlayAnimation：后续动画段（技能1 spell01_end@0.1、三技能 spell03_end@0.3）
		float animLength = (animatorContror != null) ? animatorContror.GetClipLength(clip) : 0f;
		AnimStep[] extraAnims = effect.SkillAnims(index);
		if (extraAnims != null && HasAnimator)
		{
			TimerManager animTimer = TimerManager.Instance;
			foreach (AnimStep step in extraAnims)
			{
				AnimStep captured = step;
				if (captured == null || string.IsNullOrEmpty(captured.clip))
				{
					continue;
				}
				if (animTimer != null)
				{
					animTimer.SetFrameTimer(Frames(captured.time), () => animatorContror.SkillPlay(captured.clip));
				}
				animLength = Mathf.Max(animLength, captured.time + animatorContror.GetClipLength(captured.clip));
			}
		}

		// 位移（配置 HeroTimeMove / TeleportNode）：沿自身逻辑正前方 moveDistance 米
		// 起点/朝向都取 body（逻辑真值），不能用 transform（渲染插值位置 + 模型朝向含 ModelYawOffset）
		FPVector2 forward = new FPVector2(FPMathf.Sin(body.angle), FPMathf.Cos(body.angle));
		float moveDistance = effect.SkillMoveDistance(index);
		FPVector2 moveEnd = body.position + forward * FP.FromFloat(moveDistance);

		// 目标点（TargetPoint 特效的落点）：有位移就是位移落点，没位移才是「正前方 Skill2TargetDistance 米」。
		// 原来写成 moveEnd + forward × Skill2TargetDistance，位移技能的特效会落到 位移距离 + Skill2TargetDistance 处
		FPVector2 targetPoint = ((moveDistance > 0f) ? moveEnd : (body.position + forward * FP.FromFloat(Skill2TargetDistance)));
		effect.PlaySkill(index, targetPoint.ToVecter3());

		// 有位移就把范围判定推迟到落地（配置里 HeroTimeMove / TeleportNode 之后才接 RangeHit）
		if (moveDistance > 0f)
		{
			MoveEndX = moveEnd.x;
			MoveEndZ = moveEnd.z;
			MoveFrames = Frames(effect.SkillMoveTime(index) + effect.SkillMoveDuration(index));
			if (MoveFrames <= 0)
			{
				EndMove();
			}
		}
		else
		{
			SkillOver();
		}

		int minLock = Mathf.Max(SkillLockFrames, effect.SkillLockFrames(index));
		ATKCD = Mathf.Max(ATKCD, Mathf.Max(minLock, LockFrames(animLength)));
	}

	/// <summary>秒 → 逻辑帧</summary>
	private static int Frames(float seconds)
	{
		return Mathf.Max(0, Mathf.RoundToInt(seconds * LogicFps));
	}

	/// <summary>本地单机路径（inputAction：移动量已含 0.5 的档位，再乘 3）</summary>
	public void Apply(inputAction input)
	{
		ApplyCore(input.horizontal, input.vertical, input.attack, input.Skill_1, input.Skill_2, input.Skill_3, 3f);
	}

	/// <summary>
	/// 联机路径：服务端原样带回客户端采样的移动量（同样是 0.5 档位）。
	/// ★ [修复] 2026-12-07：倍率与本地路径统一成 3（原来 2/1 差一倍，本地测试和联机手感不一致，
	/// 两端里只要有一端走本地路径就会「一边快一边慢」）。
	/// </summary>
	public void Apply(HeroPosition input)
	{
		ApplyCore(input.Horizental, input.Vertical, input.Attack, input.Skill, input.Skill2, input.Skill3, 3f);
	}

	/// <summary>
	/// 两条 Apply 的公共逻辑（保持与反编译版本等价，另外加上「空闲才能动作」的约束）：
	/// 忙碌（ATKCD > 0，普攻前摇/后摇或技能施法锁）期间不吃移动输入、不转向、不播 run、不能再出招；
	/// 只有空闲帧才能开始移动或出招。
	/// </summary>
	private void ApplyCore(float horizontal, float vertical, bool attack, bool skill, bool skill2, bool skill3, float speedScale)
	{
		Body b = EnsureBody();
		FP scale = FP.FromFloat(speedScale);
		b.speed.x = FP.FromFloat(horizontal) * scale;
		b.speed.z = FP.FromFloat(vertical) * scale;

		// ★ [变更] 2026-12-02：`ATKCD > 0` 是统一的「忙碌」通道 ——
		// 普攻把它设成 ATKcount、技能把它顶到 SkillLockFrames（取两者较大值）。
		// 由于 ATKCD 本来就在 StateSnapshot.HeroState 里，重连后锁状态能自然恢复，不需要改协议。
		bool busy = ATKCD > 0;
		bool startAttack = !busy && attack;
		// ★ [新增] 2026-12-07：技能 1 走循环（下一个），技能 2/3 固定触发；同一帧只出一个技能，按 1→2→3 优先
		int startSkill = 0;
		if (!busy)
		{
			if (skill)
			{
				startSkill = -1;
			}
			else if (skill2)
			{
				startSkill = 2;
			}
			else if (skill3)
			{
				startSkill = 3;
			}
		}
		bool moving = (horizontal != 0f || vertical != 0f) && !busy && !startAttack && startSkill == 0;

		if (busy || startAttack || startSkill != 0)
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
		if (startSkill != 0)
		{
			StartSkill(startSkill == -1 ? 0 : startSkill);
		}
	}

	/// <summary>锁帧数：用动画长度（秒）换算成逻辑帧，读不到用 FallbackLockSeconds 兜底（只在第一次告警）。</summary>
	private int LockFrames(float seconds)
	{
		if (seconds > 0f)
		{
			return Mathf.Max(1, Mathf.CeilToInt(seconds * LogicFps));
		}
		if (!warnedClipFallback)
		{
			warnedClipFallback = true;
			Debug.LogWarning($"[表现] {name}：读不到动画片段长度，锁时长用兜底 {FallbackLockSeconds:F2}s");
		}
		return Mathf.Max(1, Mathf.CeilToInt(FallbackLockSeconds * LogicFps));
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

		int combo = ComboCount;

		if (effect != null)
		{
			effect.PlayAttack(combo);
		}

		TimerManager timer = TimerManager.Instance;
		if (timer != null)
		{
			timer.SetFrameTimer(HitCheckDelayFrames, () =>
			{
				GameManeger gm = GameManeger.Instance;
				if (gm != null && gm.PhysicsWorld != null)
				{
					foreach (Body hit in body.Attack(gm.PhysicsWorld.bodies))
					{
						if (effect != null)
						{
							effect.PlayAttackHit(hit.position.ToVecter3());
						}
					}
				}
			});
		}
		else
		{
			// ★ [修复] 场景里没有 TimerManager 时不要让逻辑帧抛异常（只是没有伤害判定）
			WarnMissingVisual("TimerManager");
		}

		ComboCooldown = ComboCooldownFrames;
		// ★ [变更] 2026-12-02：锁到攻击动画播完（连招 1/2/3 → 状态 attack01/02/03），至少 ATKcount 帧。
		// 读不到动画长度时用 FallbackLockSeconds 兜底。
		ATKCD = Mathf.Max(ATKcount, LockFrames(animatorContror != null ? animatorContror.GetAttackClipLength(ComboCount) : 0f));
	}

	public override void TakeDamage(int damage)
	{
		HP -= damage;
		if (HP <= 0 && !isDead)
		{
			if (HasAnimator)
			{
				animatorContror.DeathPlay();
			}
			isDead = true;
		}
		//if (HPbar != null)
		//{
		//	HPSlider.SetHP(HP / 100f);
		//}
	}

	private void OnDrawGizmos()
	{
		Vector3 val = transform.position + Vector3.forward * 3f;
		Gizmos.color = Color.yellow;
		Gizmos.DrawWireCube(val, new Vector3(4f, 0f, 8f));

		Gizmos.color = Color.green;
		Vector3 center = (body != null) ? body.position.ToVecter3() : new Vector3(BodyPos.x, 0f, BodyPos.y);
		DrawCircle(center + Vector3.up * 0.03f, BodyRadius);
	}

	private static void DrawCircle(Vector3 center, float radius)
	{
		int segments = 32;
		Vector3 previous = center + new Vector3(radius, 0f, 0f);
		for (int i = 1; i <= segments; i++)
		{
			float radians = 360f * i / segments * Mathf.Deg2Rad;
			Vector3 current = center + new Vector3(Mathf.Cos(radians) * radius, 0f, Mathf.Sin(radians) * radius);
			Gizmos.DrawLine(previous, current);
			previous = current;
		}
	}
}
