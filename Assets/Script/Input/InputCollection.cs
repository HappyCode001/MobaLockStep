// 职责：键盘输入 15Hz 采样（减周期写法，恒 15Hz）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转与多余局部变量、protobuf 只序列化一次、抽轴档位私有方法与 const（数值不变）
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

	// 采样周期：15Hz（原值 0.0666f）
	private const float SampleInterval = 0.0666f;

	// 键盘轴档位：只取 ±0.5（原值 0.5）
	private const float AxisGear = 0.5f;

	private bool attackLatched;

	private bool skillLatched;

	// ★ [新增] 2026-12-07：技能 2（G）/ 技能 3（H）的一次性锁存
	private bool skill2Latched;

	private bool skill3Latched;

	private void Start()
	{
		print("InputCollection Start");
	}

	// ★ [新增] 2026-12-07：屏幕方向 → 世界 XZ。摇杆/键盘的「前后左右」按相机水平朝向旋转，
	// 相机 yaw 45° 时「上」= (0.707, 0.707)，而不是世界 +Z。采样端转换，报文里带的是世界值。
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
			// ★ [新增] 2026-12-07：UI 摇杆有量就顶掉键盘轴（同一队列，不另开采样器，逻辑帧仍是 15Hz）
			bool uiStick = AndroidInput.StickX != 0f || AndroidInput.StickY != 0f;
			// 每个轴只取一次（同一帧内值恒定），再统一压成档位
			float screenVertical = uiStick ? AndroidInput.StickY : SnapAxis(Input.GetAxis("Vertical"));
			float screenHorizontal = uiStick ? AndroidInput.StickX : SnapAxis(Input.GetAxis("Horizontal"));
			// ★ [新增] 2026-12-07：摇杆/键盘都按屏幕方向走（相机 yaw 决定），后面统一用世界值
			Vector2 world = ScreenToWorld(screenHorizontal, screenVertical);
			float horizontal = world.x;
			float vertical = world.y;
			float rotation = Input.GetAxis("Mouse X");
			// ★ [变更] 2026-12-02：普攻只在「按下」那一帧出招（锁存一次，取完即清）。
			// 不再 `|| Input.GetKey(Space)`：按住不会每 66ms 重复上行，区分点击与长按 ——
			// 长按只用来显示攻击范围（Hero 里读 GetKey），不会连打。
			// ★ [新增] 2026-12-07：UI 按钮的一次性标志也在这里消费（读完即清，与键盘锁存同语义）
			bool isAttack = attackLatched || AndroidInput.AttackDown;
			bool isSkill = skillLatched || Input.GetKey(KeyCode.F) || AndroidInput.SkillDown;
			// ★ [新增] 2026-12-07：技能 2 / 技能 3 固定触发（不参与 F 的循环）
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
			// ★ [修复] 原来 `GameManeger.Instance.KcpClient` 在 Awake 顺序不当时为 null → 每帧 NRE，
			// 采样被打断（表现为按键完全没反应）。未联网时直接跳过上行。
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
			// ★ [修复] 2026-12-07：只有本地单测才有人消费这个队列（GameManeger.Update 里 isLocalTest 才出队）。
			// 联机模式下原来每 66ms 压一条没人取 → 队列无限增长。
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
