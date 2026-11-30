// 职责：移动端输入采样：虚拟摇杆/攻击/技能按钮 → 15Hz 生成 HeroPosition
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System;
using Google.Protobuf;
using UnityEngine;
using UnityEngine.Events;
using Object = UnityEngine.Object;

public class AndroidInput : MonoBehaviour
{
	public VirtualJoyStick joystick;

	public VirtualButten skillButton;

	public VirtualButten attackButton;

	private int FrameId = 0;

	private int PlayerId = 0;

	private float horizontal = 0f;

	private float vertical = 0f;

	private float rotation = 0f;

	private bool attack = false;

	private bool skill_1 = false;

	private float time = 0f;

	private const float SampleInterval = 0.0666f;

	private void OnEnable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.AddListener((UnityAction)OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.AddListener((UnityAction)OnAttack);
		}
	}

	private void OnAttack()
	{
		attack = true;
	}

	private void OnJump()
	{
		skill_1 = true;
	}

	private void OnDisable()
	{
		if (skillButton != null)
		{
			skillButton.onDown.RemoveListener((UnityAction)OnJump);
		}
		if (attackButton != null)
		{
			attackButton.onDown.RemoveListener((UnityAction)OnAttack);
		}
	}

	private void Start()
	{
		PlayerId = (int)KcpClient.Instance.conv;
	}

	private void Update()
	{
		Vector2 val = (joystick != null ? joystick.Value : Vector2.zero);
		if (val.sqrMagnitude < 0.0001f)
		{
			val = Vector2.zero;
		}
		horizontal = val.x;
		vertical = val.y;
		time += Time.deltaTime;
		if (time >= 0.0666f)
		{
			HeroPosition heroPosition = new HeroPosition
			{
				FrameID = FrameId,
				Player = PlayerId,
				Vertical = vertical,
				Horizental = horizontal,
				Rotation = rotation,
				Attack = attack,
				Skill = skill_1,
				ClientMs = (long)KcpClient.NowMs
			};
			byte[] bytes = BitConverter.GetBytes(1);
			byte[] array = new byte[bytes.Length + MessageExtensions.ToByteArray((IMessage)(object)heroPosition).Length];
			Buffer.BlockCopy(bytes, 0, array, 0, bytes.Length);
			Buffer.BlockCopy(MessageExtensions.ToByteArray((IMessage)(object)heroPosition), 0, array, bytes.Length, MessageExtensions.ToByteArray((IMessage)(object)heroPosition).Length);
			// ★ [修复] 同上：GameManeger.KcpClient 在 Awake 顺序不当时为 null，这里不能让采样抛异常
			KcpClient net = KcpClient.Instance;
			if (net != null)
			{
				net.SendAsync(array, array.Length);
			}
			attack = false;
			skill_1 = false;
			FrameId++;
			time -= 0.0666f;
		}
	}
}
