// 职责：键盘输入 15Hz 采样（减周期写法，恒 15Hz）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using System.Collections.Generic;
using Google.Protobuf;
using UnityEngine;

public class InputCollection : MonoBehaviour
{
	public int FrameId = 0;

	public float time = 0f;

	public bool isTest = false;

	public static Queue<inputAction> actions = new Queue<inputAction>();

	private const float SampleInterval = 0.0666f;

	private bool attackLatched;

	private bool skillLatched;

	private void Start()
	{
		MonoBehaviour.print((object)"InputCollection Start");
	}

	private void Update()
	{
		if (Input.GetKeyDown((KeyCode)32))
		{
			attackLatched = true;
		}
		if (Input.GetKeyDown((KeyCode)102))
		{
			skillLatched = true;
		}
		time += Time.deltaTime;
		if (time >= 0.0666f)
		{
			time -= 0.0666f;
			float num = Input.GetAxis("Vertical");
			float num2 = Input.GetAxis("Horizontal");
			float axis = Input.GetAxis("Mouse X");
			bool flag = attackLatched || Input.GetKey((KeyCode)32);
			bool flag2 = skillLatched || Input.GetKey((KeyCode)102);
			attackLatched = false;
			skillLatched = false;
			if (Input.GetAxis("Vertical") > 0f)
			{
				num = 0.5f;
			}
			if (Input.GetAxis("Vertical") < 0f)
			{
				num = -0.5f;
			}
			if (Input.GetAxis("Vertical") == 0f)
			{
				num = 0f;
			}
			if (Input.GetAxis("Horizontal") > 0f)
			{
				num2 = 0.5f;
			}
			if (Input.GetAxis("Horizontal") < 0f)
			{
				num2 = -0.5f;
			}
			if (Input.GetAxis("Horizontal") == 0f)
			{
				num2 = 0f;
			}
			HeroPosition heroPosition = new HeroPosition();
			heroPosition = ((!isTest) ? new HeroPosition
			{
				FrameID = FrameId,
				Player = (int)KcpClient.Instance.conv,
				Vertical = num,
				Horizental = num2,
				Rotation = axis,
				Attack = flag,
				Skill = flag2,
				ClientMs = (long)KcpClient.NowMs
			} : new HeroPosition
			{
				FrameID = FrameId,
				Player = 55,
				Vertical = num,
				Horizental = num2,
				Rotation = axis,
				Attack = flag,
				ClientMs = (long)KcpClient.NowMs
			});
			inputAction item = new inputAction
			{
				vertical = num,
				horizontal = num2,
				rotation = axis,
				attack = flag,
				Skill_1 = flag2
			};
			if (num == 0f && num2 == 0f && axis == 0f && !flag)
			{
				item.isBlank = true;
			}
			actions.Enqueue(item);
			byte[] bytes = BitConverter.GetBytes(1);
			byte[] array = new byte[bytes.Length + MessageExtensions.ToByteArray((IMessage)(object)heroPosition).Length];
			Buffer.BlockCopy(bytes, 0, array, 0, bytes.Length);
			Buffer.BlockCopy(MessageExtensions.ToByteArray((IMessage)(object)heroPosition), 0, array, bytes.Length, MessageExtensions.ToByteArray((IMessage)(object)heroPosition).Length);
			if (!isTest)
			{
				// ★ [修复] 原来 `GameManeger.Instance.KcpClient` 在 Awake 顺序不当时为 null → 每帧 NRE，
				// 采样被打断（表现为按键完全没反应）。未联网时直接跳过上行。
				KcpClient net = KcpClient.Instance;
				if (net != null)
				{
					net.SendAsync(array, array.Length);
				}
			}
			FrameId++;
		}
	}
}
