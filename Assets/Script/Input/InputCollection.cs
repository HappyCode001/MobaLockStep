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

	private void Start()
	{
		print("InputCollection Start");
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
		time += Time.deltaTime;
		if (time >= SampleInterval)
		{
			time -= SampleInterval;
			// 每个轴只取一次（同一帧内值恒定），再统一压成档位
			float vertical = SnapAxis(Input.GetAxis("Vertical"));
			float horizontal = SnapAxis(Input.GetAxis("Horizontal"));
			float rotation = Input.GetAxis("Mouse X");
			bool isAttack = attackLatched || Input.GetKey(KeyCode.Space);
			bool isSkill = skillLatched || Input.GetKey(KeyCode.F);
			attackLatched = false;
			skillLatched = false;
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
				Skill_1 = isSkill
			};
			if (vertical == 0f && horizontal == 0f && rotation == 0f && !isAttack)
			{
				item.isBlank = true;
			}
			actions.Enqueue(item);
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
