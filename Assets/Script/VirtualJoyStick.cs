using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.EventSystems;

public class VirtualJoyStick : MonoBehaviour, IPointerDownHandler, IEventSystemHandler, IDragHandler, IPointerUpHandler
{
	[Header("引用")]
	[Tooltip("摇杆手柄，必须是摇杆底盘（或同尺寸节点）的子物体")]
	public RectTransform handle;

	[Header("参数")]
	[Range(0.1f, 1f)]
	public float handleRange = 1f;

	[Range(0f, 1f)]
	public float deadZone = 0.12f;

	private RectTransform _area;

	private Camera _uiCamera;

	private bool _tracking;

	public Vector2 Value
	{
		[CompilerGenerated]
		get
		{
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			return field;
		}
		[CompilerGenerated]
		private set
		{
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			//IL_0002: Unknown result type (might be due to invalid IL or missing references)
			field = value;
		}
	}

	public bool IsHeld { get; private set; }

	private void Awake()
	{
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Expected Obj, but got Unknown
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Invalid comparison between Unknown and I4
		//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ad: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d6: Unknown result type (might be due to invalid IL or missing references)
		_area = (RectTransform)((Component)this).transform;
		Canvas componentInParent = ((Component)this).GetComponentInParent<Canvas>();
		if ((Object)(object)componentInParent != (Object)null && (int)componentInParent.renderMode > 0)
		{
			_uiCamera = componentInParent.worldCamera;
		}
		if ((Object)(object)handle != (Object)null)
		{
			if ((Object)(object)((Transform)handle).parent != (Object)(object)_area)
			{
				Debug.LogWarning((object)("[" + ((Object)this).name + "] Handle 建议作为 Background 的子物体，否则位置可能不对"), (Object)(object)this);
			}
			RectTransform val = handle;
			Vector2 anchorMin = (handle.anchorMax = new Vector2(0.5f, 0.5f));
			val.anchorMin = anchorMin;
			handle.pivot = new Vector2(0.5f, 0.5f);
			handle.anchoredPosition = Vector2.zero;
		}
	}

	public void OnPointerDown(PointerEventData e)
	{
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		if (!_tracking)
		{
			_tracking = true;
			IsHeld = true;
			UpdateValue(e.position);
		}
	}

	public void OnDrag(PointerEventData e)
	{
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		if (_tracking)
		{
			UpdateValue(e.position);
		}
	}

	public void OnPointerUp(PointerEventData e)
	{
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		if (_tracking)
		{
			_tracking = false;
			IsHeld = false;
			Value = Vector2.zero;
			if ((Object)(object)handle != (Object)null)
			{
				handle.anchoredPosition = Vector2.zero;
			}
		}
	}

	private void UpdateValue(Vector2 screenPos)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		//IL_0049: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_005d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Unknown result type (might be due to invalid IL or missing references)
		//IL_008a: Unknown result type (might be due to invalid IL or missing references)
		//IL_008f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bf: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_0112: Unknown result type (might be due to invalid IL or missing references)
		//IL_0115: Unknown result type (might be due to invalid IL or missing references)
		Vector2 val = default;
		if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(_area, screenPos, _uiCamera, ref val))
		{
			return;
		}
		Vector2 val2 = val;
		Rect rect = _area.rect;
		Vector2 val3 = val2 - rect.center;
		rect = _area.rect;
		float width = rect.width;
		rect = _area.rect;
		float num = Mathf.Min(width, rect.height) * 0.5f;
		if (!(num <= 0.01f))
		{
			Vector2 val4 = val3 / num;
			if (val4.sqrMagnitude > 1f)
			{
				val4 = val4.normalized;
			}
			Value = ((val4.magnitude < deadZone) ? Vector2.zero : val4);
			if ((Object)(object)handle != (Object)null)
			{
				float num2 = num * handleRange;
				rect = handle.rect;
				float num3 = Mathf.Max(0f, num2 - rect.width * 0.5f);
				handle.anchoredPosition = val4 * num3;
			}
		}
	}

	private void OnDisable()
	{
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		_tracking = false;
		IsHeld = false;
		Value = Vector2.zero;
		if ((Object)(object)handle != (Object)null)
		{
			handle.anchoredPosition = Vector2.zero;
		}
	}
}
