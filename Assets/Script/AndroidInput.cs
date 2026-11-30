using System;
using Google.Protobuf;
using UnityEngine;
using UnityEngine.Events;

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
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Expected Obj, but got Unknown
		//IL_004e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Expected Obj, but got Unknown
		if (Object.op_Implicit((Object)(object)skillButton))
		{
			skillButton.onDown.AddListener((UnityAction)OnJump);
		}
		if (Object.op_Implicit((Object)(object)attackButton))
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
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Expected Obj, but got Unknown
		//IL_004e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Expected Obj, but got Unknown
		if (Object.op_Implicit((Object)(object)skillButton))
		{
			skillButton.onDown.RemoveListener((UnityAction)OnJump);
		}
		if (Object.op_Implicit((Object)(object)attackButton))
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
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_000e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		Vector2 val = (Object.op_Implicit((Object)(object)joystick) ? joystick.Value : Vector2.zero);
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
			GameManeger.Instance.KcpClient.SendAsync(array, array.Length);
			attack = false;
			skill_1 = false;
			FrameId++;
			time -= 0.0666f;
		}
	}
}
