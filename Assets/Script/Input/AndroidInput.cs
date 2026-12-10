// 职责：移动端输入采样：虚拟摇杆/攻击/技能按钮 → 15Hz 生成 HeroPosition
using System;
using Google.Protobuf;
using UnityEngine;

public class AndroidInput : MonoBehaviour
{
	// 虚拟摇杆（移动方向）
	public VirtualJoyStick joystick;

	// 技能按钮
	public VirtualButten skillButton;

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

	private bool skill_2 = false;

	private bool skill_3 = false;

	private float time = 0f;

	// 摇杆/按钮 → 本地单测路径的中转值（InputCollection 每周期读，读完即清）
	public static float StickX;

	public static float StickY;

	public static bool AttackDown;

	public static bool SkillDown;

	public static bool Skill2Down;

	public static bool Skill3Down;

	// 普攻按钮是否按住（只给 Hero 显示攻击范围，不参与逻辑）
	public static bool AttackHeld;

	// 摇杆满推档位：与键盘档位（InputCollection.AxisGear）一致，避免摇杆比键盘快一倍
	private const float StickGear = 0.5f;

	// 采样周期：15Hz
	private const float SampleInterval = 0.0666f;

	// 摇杆死区平方（0.01 的平方）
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
			// PC 上 InputCollection 已在发同一玩家的输入帧，重复上行会被 TakeLatest 取成 0，移动就会一顿一顿、平均变慢，这里只让 Android 发
			if (Application.platform == RuntimePlatform.Android)
			{
				// 报文里带世界方向（按相机 yaw 换算），StickX/StickY 仍是屏幕原值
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
				// 单例在 Awake 顺序不当时为 null，采样不能抛异常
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
