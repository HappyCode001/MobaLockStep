// 职责：移动端虚拟摇杆（uGUI EventSystem 拖拽）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去 Component/Object 强转与编译器临时变量、缓存 rect 读取、提 const（数值与事件顺序不变）
using UnityEngine;
using UnityEngine.EventSystems;

public class VirtualJoyStick : MonoBehaviour, IPointerDownHandler, IEventSystemHandler, IDragHandler, IPointerUpHandler
{
	// 摇杆手柄：是底盘（或同尺寸节点）的子物体
	[Header("引用")]
	[Tooltip("摇杆手柄，必须是摇杆底盘（或同尺寸节点）的子物体")]
	public RectTransform handle;

	// 手柄最大行程：相对底盘可用半径的比例
	[Header("参数")]
	[Range(0.1f, 1f)]
	public float handleRange = 1f;

	// 死区：小于该比例的方向视为回中
	[Range(0f, 1f)]
	public float deadZone = 0.12f;

	// 底盘有效半径下限（原值 0.01f）：小于等于它就不算值
	private const float MinRadius = 0.01f;

	private RectTransform _area;

	private Camera _uiCamera;

	private bool _tracking;

	private Vector2 _value;

	// 当前摇杆值（已按半径归一化，长度 ≤ 1；松手/禁用即归零）
	public Vector2 Value
	{
		get { return _value; }
		private set { _value = value; }
	}

	// 是否正被按住（按下到抬起之间为 true）
	public bool IsHeld { get; private set; }

	private void Awake()
	{
		_area = (RectTransform)transform;
		Canvas canvas = GetComponentInParent<Canvas>();
		// 原写法 (int)renderMode > 0：非 Overlay 模式才需要 UI 相机
		if (canvas != null && canvas.renderMode != RenderMode.ScreenSpaceOverlay)
		{
			_uiCamera = canvas.worldCamera;
		}
		if (handle != null)
		{
			if (handle.parent != _area)
			{
				Debug.LogWarning("[" + name + "] Handle 建议作为 Background 的子物体，否则位置可能不对", this);
			}
			// 手柄锚点/轴心统一居中（原写法 anchorMax、anchorMin 各赋一次同一个值）
			Vector2 center = new Vector2(0.5f, 0.5f);
			handle.anchorMax = center;
			handle.anchorMin = center;
			handle.pivot = center;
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
			if (handle != null)
			{
				handle.anchoredPosition = Vector2.zero;
			}
		}
	}

	private void UpdateValue(Vector2 screenPos)
	{
		Vector2 local;
		if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(_area, screenPos, _uiCamera, out local))
		{
			return;
		}
		// 底盘 rect 在一次求值内不变，缓存避免重复取
		Rect rect = _area.rect;
		Vector2 offset = local - rect.center;
		float radius = Mathf.Min(rect.width, rect.height) * 0.5f;
		if (radius <= MinRadius)
		{
			return;
		}
		Vector2 dir = offset / radius;
		if (dir.sqrMagnitude > 1f)
		{
			dir = dir.normalized;
		}
		Value = ((dir.magnitude < deadZone) ? Vector2.zero : dir);
		if (handle != null)
		{
			float travel = radius * handleRange;
			float limit = Mathf.Max(0f, travel - handle.rect.width * 0.5f);
			handle.anchoredPosition = dir * limit;
		}
	}

	private void OnDisable()
	{
		_tracking = false;
		IsHeld = false;
		Value = Vector2.zero;
		if (handle != null)
		{
			handle.anchoredPosition = Vector2.zero;
		}
	}
}
