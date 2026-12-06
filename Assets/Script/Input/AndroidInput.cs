// 职责：移动端输入采样：虚拟摇杆/攻击/技能按钮 → 15Hz 生成 HeroPosition
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转与无用 using、protobuf 只序列化一次、提 const 与注释（采样时序不变）
using System;
using Google.Protobuf;
using UnityEngine;

public class AndroidInput : MonoBehaviour
{
	// 虚拟摇杆（移动方向）
	public VirtualJoyStick joystick;

	// 技能按钮
	public VirtualButten skillButton;

	// ★ [新增] 2026-12-07：技能 2 / 技能 3 按钮
	public VirtualButten skillButton2;

	public VirtualButten skillButton3;
	
	

	// 普攻按钮
	public VirtualButten attackButton;

	private int FrameId = 0;

	private int PlayerId = 0;

	private float horizontal = 0f;

	private float vertical = 0f;

	private float rotation = 0f;

	private bool attack = false;

	private bool skill_1 = false;

	// ★ [新增] 2026-12-07：技能 2 / 技能 3 的一次性标志
	private bool skill_2 = false;

	private bool skill_3 = false;

	private float time = 0f;

	// ★ [新增] 2026-12-07：摇杆/按钮 → 本地单测路径的中转值（InputCollection 每周期读，一次性标志读完清掉）
	public static float StickX;

	public static float StickY;

	public static bool AttackDown;

	public static bool SkillDown;

	// ★ [新增] 2026-12-07：技能 2 / 技能 3 的一次性中转
	public static bool Skill2Down;

	public static bool Skill3Down;

	// 普攻按钮是否按住（只给 Hero 显示攻击范围，不参与逻辑）
	public static bool AttackHeld;

	// 摇杆满推档位：与键盘档位（InputCollection.AxisGear）一致，避免摇杆比键盘快一倍
	private const float StickGear = 0.5f;

	// 采样周期：15Hz（原值 0.0666f）
	private const float SampleInterval = 0.0666f;

	// 摇杆死区平方（原值 0.0001f，即 0.01 的平方）
	private const float DeadZoneSqr = 0.0001f;

	private void OnEnable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.AddListener(OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.AddListener(OnAttack);
		}
		if (skillButton2 != null)
		{
			skillButton2.onDown.AddListener(OnSkill2);
		}
		if (skillButton3 != null)
		{
			skillButton3.onDown.AddListener(OnSkill3);
		}
	}

	private void OnAttack()
	{
		attack = true;
		AttackDown = true;
	}

	private void OnJump()
	{
		skill_1 = true;
		SkillDown = true;
	}

	private void OnSkill2()
	{
		skill_2 = true;
		Skill2Down = true;
	}

	private void OnSkill3()
	{
		skill_3 = true;
		Skill3Down = true;
	}

	private void OnDisable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.RemoveListener(OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.RemoveListener(OnAttack);
		}
		if (skillButton2 != null)
		{
			skillButton2.onDown.RemoveListener(OnSkill2);
		}
		if (skillButton3 != null)
		{
			skillButton3.onDown.RemoveListener(OnSkill3);
		}
	}

	private void Start()
	{
		// 本地单测会关掉 NetObeject，单例为 null：直接取 conv 会抛 NRE
		KcpClient net = KcpClient.Instance;
		if (net != null)
		{
			PlayerId = (int)net.conv;
		}
	}

	private void Update()
	{
		Vector2 stick = ((joystick != null) ? joystick.Value : Vector2.zero);
		if (stick.sqrMagnitude < DeadZoneSqr)
		{
			stick = Vector2.zero;
		}
		StickX = stick.x * StickGear;
		StickY = stick.y * StickGear;
		horizontal = StickX;
		vertical = StickY;
		AttackHeld = attackButton != null && attackButton.IsPressed;
		time += Time.deltaTime;
		if (time >= SampleInterval)
		{
			// ★ [修复] 2026-12-07：PC 上 GameManeger.InitHero 已经给本地英雄挂了 InputCollection，
			// 它每 66ms 也在发同一个玩家的输入帧。AndroidInput 再发一份，两份帧在服务端队列里交替，
			// TakeLatest 取「最后一条」→ 摇杆不动的那一份把移动量写成 0，表现就是移动一顿一顿、平均变慢。
			// 只让 Android 平台发（与 GameManeger.InitHero 的平台分支一致）。
			if (Application.platform == RuntimePlatform.Android)
			{
				// ★ [新增] 2026-12-07：报文里带世界方向（按相机 yaw 换算），StickX/StickY 仍是屏幕原值
				Vector2 world = InputCollection.ScreenToWorld(horizontal, vertical);
				HeroPosition heroPosition = new HeroPosition
				{
					FrameID = FrameId,
					Player = PlayerId,
					Vertical = world.y,
					Horizental = world.x,
					Rotation = rotation,
					Attack = attack,
					Skill = skill_1,
					Skill2 = skill_2,
					Skill3 = skill_3,
					ClientMs = (long)KcpClient.NowMs
				};
				// 上行报文：4 字节小端 mesType=1 + protobuf body（body 只序列化一次）
				byte[] header = BitConverter.GetBytes(1);
				byte[] body = heroPosition.ToByteArray();
				byte[] array = new byte[header.Length + body.Length];
				Buffer.BlockCopy(header, 0, array, 0, header.Length);
				Buffer.BlockCopy(body, 0, array, header.Length, body.Length);
				// ★ [修复] 同上：GameManeger.KcpClient 在 Awake 顺序不当时为 null，这里不能让采样抛异常
				KcpClient net = KcpClient.Instance;
				if (net != null)
				{
					net.SendAsync(array, array.Length);
				}
			}
			// 按钮是「一次性触发」：发完这一帧就清标志（顺序不要提前）
			attack = false;
			skill_1 = false;
			skill_2 = false;
			skill_3 = false;
			FrameId++;
			time -= SampleInterval;
		}
	}
}
