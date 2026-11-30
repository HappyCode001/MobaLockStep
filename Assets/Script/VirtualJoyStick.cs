// 职责：移动端虚拟摇杆（uGUI EventSystem 拖拽）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.EventSystems;
using Object = UnityEngine.Object;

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

	private Vector2 _value;

	public Vector2 Value
	{
		get
		{
			return _value;
		}
		private set
		{
			_value = value;
		}
	}

	public bool IsHeld { get; private set; }

	private void Awake()
	{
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
		if (!_tracking)
		{
			_tracking = true;
			IsHeld = true;
			UpdateValue(e.position);
		}
	}

	public void OnDrag(PointerEventData e)
	{
		if (_tracking)
		{
			UpdateValue(e.position);
		}
	}

	public void OnPointerUp(PointerEventData e)
	{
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
		Vector2 val = default;
		if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(_area, screenPos, _uiCamera, out val))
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
		_tracking = false;
		IsHeld = false;
		Value = Vector2.zero;
		if ((Object)(object)handle != (Object)null)
		{
			handle.anchoredPosition = Vector2.zero;
		}
	}
}
