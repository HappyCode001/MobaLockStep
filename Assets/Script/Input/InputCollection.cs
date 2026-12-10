// 职责：键盘输入 15Hz 采样（减周期写法，恒 15Hz）
using System;
using System.Collections.Generic;
using Google.Protobuf;
using UnityEngine;

public class InputCollection : MonoBehaviour
{
	// 当前逻辑帧号：每采样一次 +1
	public int FrameId = 0;

	// 采样累加器：满一个周期就“减周期”（不要改成清零）
	public float time = 0f;

	// 单机自测开关：true 时不上行，Player 固定 55
	public bool isTest = false;

	// 采样出的单帧输入（本地单机路径消费）
	public static Queue<inputAction> actions = new Queue<inputAction>();

	// 采样周期：15Hz
	private const float SampleInterval = 0.0666f;

	// 键盘轴档位：只取 ±0.5
	private const float AxisGear = 0.5f;

	private bool attackLatched;

	private bool skillLatched;

	private bool skill2Latched;

	private bool skill3Latched;

	private void Start()
	{
		print("InputCollection Start");
	}

	// 采样端把屏幕方向转成世界方向（按相机 yaw 水平旋转，报文里带世界值）
	public static Vector2 ScreenToWorld(float horizontal, float vertical)
	{
		Camera cam = Camera.main;
		if (cam == null)
		{
			return new Vector2(horizontal, vertical);
		}
		float yaw = cam.transform.eulerAngles.y * Mathf.Deg2Rad;
		float sin = Mathf.Sin(yaw);
		float cos = Mathf.Cos(yaw);
		return new Vector2(horizontal * cos + vertical * sin, vertical * cos - horizontal * sin);
	}

	// 键盘轴 → 档位：>0 → 0.5、<0 → -0.5、==0 → 0，其余值（如 NaN）原样返回
	private static float SnapAxis(float raw)
	{
		if (raw > 0f)
		{
			return AxisGear;
		}
		if (raw < 0f)
		{
			return -AxisGear;
		}
		if (raw == 0f)
		{
			return 0f;
		}
		return raw;
	}

	private void Update()
	{
		// 按下当帧也算一次攻击/技能（短暂锁存，避免采样点错过按键）
		if (Input.GetKeyDown(KeyCode.Space))
		{
			attackLatched = true;
		}
		if (Input.GetKeyDown(KeyCode.F))
		{
			skillLatched = true;
		}
		if (Input.GetKeyDown(KeyCode.G))
		{
			skill2Latched = true;
		}
		if (Input.GetKeyDown(KeyCode.H))
		{
			skill3Latched = true;
		}
		time += Time.deltaTime;
		if (time >= SampleInterval)
		{
			time -= SampleInterval;
			// UI 摇杆有量就顶掉键盘轴（同一队列，不另开采样器，逻辑帧仍是 15Hz）
			bool uiStick = AndroidInput.StickX != 0f || AndroidInput.StickY != 0f;
			// 每个轴只取一次（同一帧内值恒定），再统一压成档位
			float screenVertical = uiStick ? AndroidInput.StickY : SnapAxis(Input.GetAxis("Vertical"));
			float screenHorizontal = uiStick ? AndroidInput.StickX : SnapAxis(Input.GetAxis("Horizontal"));
			// 摇杆/键盘都按屏幕方向走（相机 yaw 决定），后面统一用世界值
			Vector2 world = ScreenToWorld(screenHorizontal, screenVertical);
			float horizontal = world.x;
			float vertical = world.y;
			float rotation = Input.GetAxis("Mouse X");
			// 普攻只在按下那一帧出招（锁存一次，取完即清），按住不重复上行也不连打
			bool isAttack = attackLatched || AndroidInput.AttackDown;
			bool isSkill = skillLatched || Input.GetKey(KeyCode.F) || AndroidInput.SkillDown;
			// 技能 1/2/3 与 F/G/H（及三个按钮）一对一
			bool isSkill2 = skill2Latched || Input.GetKey(KeyCode.G) || AndroidInput.Skill2Down;
			bool isSkill3 = skill3Latched || Input.GetKey(KeyCode.H) || AndroidInput.Skill3Down;
			attackLatched = false;
			skillLatched = false;
			skill2Latched = false;
			skill3Latched = false;
			AndroidInput.AttackDown = false;
			AndroidInput.SkillDown = false;
			AndroidInput.Skill2Down = false;
			AndroidInput.Skill3Down = false;
			// 单例在 Awake 顺序不当时为 null，未联网直接跳过上行（否则每帧 NRE 打断采样）
			KcpClient net = KcpClient.Instance;
			HeroPosition heroPosition = ((!isTest) ? new HeroPosition
			{
				FrameID = FrameId,
				Player = ((net != null) ? (int)net.conv : 0),
				Vertical = vertical,
				Horizental = horizontal,
				Rotation = rotation,
				Attack = isAttack,
				Skill = isSkill,
				Skill2 = isSkill2,
				Skill3 = isSkill3,
				ClientMs = (long)KcpClient.NowMs
			} : new HeroPosition
			{
				FrameID = FrameId,
				Player = 55,
				Vertical = vertical,
				Horizental = horizontal,
				Rotation = rotation,
				Attack = isAttack,
				ClientMs = (long)KcpClient.NowMs
			});
			inputAction item = new inputAction
			{
				vertical = vertical,
				horizontal = horizontal,
				rotation = rotation,
				attack = isAttack,
				Skill_1 = isSkill,
				Skill_2 = isSkill2,
				Skill_3 = isSkill3
			};
			if (vertical == 0f && horizontal == 0f && rotation == 0f && !isAttack)
			{
				item.isBlank = true;
			}
			// 只有本地单测才消费这个队列，联机时不入队（否则队列无限增长）
			if (isTest)
			{
				actions.Enqueue(item);
			}
			// 上行报文：4 字节小端 mesType=1 + protobuf body（body 只序列化一次）
			byte[] header = BitConverter.GetBytes(1);
			byte[] body = heroPosition.ToByteArray();
			byte[] array = new byte[header.Length + body.Length];
			Buffer.BlockCopy(header, 0, array, 0, header.Length);
			Buffer.BlockCopy(body, 0, array, header.Length, body.Length);
			if (!isTest)
			{
				if (net != null)
				{
					net.SendAsync(array, array.Length);
				}
			}
			FrameId++;
		}
	}
}
