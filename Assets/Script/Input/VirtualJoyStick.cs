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

	// ★ [新增] 2026-12-07：动态摇杆（无底盘）——手柄按下才出现在按下点，圆心就是按下点
	// 满推行程：手指离按下点这么远时 Value 到 1（参考像素，会被 CanvasScaler 缩放）
	public float travelRadius = 150f;

	// 松手后是否隐藏手柄（动态摇杆必须隐藏，否则会留一个定死的摇杆在层上）
	public bool hideWhenIdle = true;

	// 底盘有效半径下限（原值 0.01f）：小于等于它就不算值
	private const float MinRadius = 0.01f;

	private RectTransform _area;

	private Camera _uiCamera;

	private bool _tracking;

	private Vector2 _value;

	// ★ [新增] 2026-12-07：本次按下的点位（触摸区域局部坐标），动态摇杆的圆心
	private Vector2 _pressOffset;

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
		// ★ [修复] 2026-12-07：handle 没拖字段时不再静默（表现是「功能正常但手柄图标不动」），
		// 直接取第一个子物体当手柄；实在没有子物体才报错。
		if (handle == null && _area.childCount > 0)
		{
			handle = _area.GetChild(0) as RectTransform;
		}
		if (handle == null)
		{
			Debug.LogError("[" + name + "] 没有可用的摇杆手柄（handle 字段为空且没有子物体），手柄不会跟随手指", this);
		}
		else
		{
			if (handle.parent != _area)
			{
				Debug.LogWarning("[" + name + "] 手柄应作为本节点（触摸区域）的子物体，否则位置会算错", this);
			}
			// 手柄锚点/轴心统一居中（原写法 anchorMax、anchorMin 各赋一次同一个值）
			Vector2 center = new Vector2(0.5f, 0.5f);
			handle.anchorMax = center;
			handle.anchorMin = center;
			handle.pivot = center;
			handle.anchoredPosition = Vector2.zero;
			// ★ [新增] 2026-12-07：动态摇杆平时不显示，按下才出现在按下点
			// 若手柄就是本节点（脚本挂在手柄上），隐藏会把触摸区域一起关掉，所以排除这种情况
			if (hideWhenIdle && handle.gameObject != gameObject)
			{
				handle.gameObject.SetActive(false);
			}
		}
	}

	public void OnPointerDown(PointerEventData e)
	{
		if (!_tracking)
		{
			_tracking = true;
			IsHeld = true;
			// ★ [新增] 2026-12-07：把按下点记成圆心，手柄直接出现在这里（不再围绕固定底盘）
			// 注意：ScreenPointToLocalPointInRectangle 给的是「相对 pivot」的坐标，
			// 而 anchoredPosition 是「相对锚点（Awake 里固定成居中 0.5）」的坐标，差一个 rect.center。
			if (RectTransformUtility.ScreenPointToLocalPointInRectangle(_area, e.position, _uiCamera, out Vector2 pressLocal))
			{
				_pressOffset = pressLocal - _area.rect.center;
			}
			if (handle != null)
			{
				handle.gameObject.SetActive(true);
				handle.anchoredPosition = _pressOffset;
			}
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
			Release();
		}
	}

	private void UpdateValue(Vector2 screenPos)
	{
		Vector2 local;
		if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(_area, screenPos, _uiCamera, out local))
		{
			return;
		}
		// ★ [变更] 2026-12-07：圆心由「区域中心」改成「本次按下点」，半径改由 travelRadius 给（动态摇杆没有底盘 rect）
		// 统一换到锚点坐标系再相减（local 是相对 pivot，anchoredPosition 是相对中心锚点）
		Vector2 offset = (local - _area.rect.center) - _pressOffset;
		float radius = Mathf.Max(MinRadius, travelRadius);
		Vector2 dir = offset / radius;
		if (dir.sqrMagnitude > 1f)
		{
			dir = dir.normalized;
		}
		Value = ((dir.magnitude < deadZone) ? Vector2.zero : dir);
		if (handle != null)
		{
			// 手柄跟着手指走，最远到 travelRadius × handleRange
			handle.anchoredPosition = _pressOffset + dir * (radius * handleRange);
		}
	}

	// 松手/禁用：归零并把手柄收起来（动态摇杆平时不该留一个定死的圆在屏幕上）
	private void Release()
	{
		Value = Vector2.zero;
		if (handle == null)
		{
			return;
		}
		handle.anchoredPosition = Vector2.zero;
		// 若手柄就是本节点（脚本挂在手柄上），隐藏会把触摸区域一起关掉，所以排除这种情况
		if (hideWhenIdle && handle.gameObject != gameObject)
		{
			handle.gameObject.SetActive(false);
		}
	}

	private void OnDisable()
	{
		_tracking = false;
		IsHeld = false;
		Release();
	}
}
