// 职责：移动端按钮（按下/抬起 → 输入标志）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：抽出按下/抬起两个私有方法消除三处重复，去反编译临时变量与无用 using
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.EventSystems;

public class VirtualButten : MonoBehaviour, IPointerDownHandler, IEventSystemHandler, IPointerUpHandler, IPointerExitHandler
{
	// 按下时触发
	[Header("事件")]
	public UnityEvent onDown;

	// 抬起/滑出时触发
	public UnityEvent onUp;

	// 按下后手指滑出按钮区域是否视为松手
	[Header("参数")]
	[Tooltip("按下后手指滑出按钮区域是否视为松手")]
	public bool releaseOnExit = false;

	// 当前是否处于按下状态
	public bool IsPressed { get; private set; }

	public void OnPointerDown(PointerEventData e)
	{
		if (!IsPressed)
		{
			RaiseDown();
		}
	}

	public void OnPointerUp(PointerEventData e)
	{
		if (IsPressed)
		{
			RaiseUp();
		}
	}

	public void OnPointerExit(PointerEventData e)
	{
		if (releaseOnExit && IsPressed)
		{
			RaiseUp();
		}
	}

	private void OnDisable()
	{
		if (IsPressed)
		{
			RaiseUp();
		}
	}

	// 置按下态并派发 onDown（先改状态再派发，与原先一致）
	private void RaiseDown()
	{
		IsPressed = true;
		if (onDown != null)
		{
			onDown.Invoke();
		}
	}

	// 置抬起态并派发 onUp（先改状态再派发，与原先一致）
	private void RaiseUp()
	{
		IsPressed = false;
		if (onUp != null)
		{
			onUp.Invoke();
		}
	}
}
