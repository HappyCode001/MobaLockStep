using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.Events;

public class VirtualButten : MonoBehaviour, IPointerDownHandler, IEventSystemHandler, IPointerUpHandler, IPointerExitHandler
{
	[Header("事件")]
	public UnityEvent onDown;

	public UnityEvent onUp;

	[Header("参数")]
	[Tooltip("按下后手指滑出按钮区域是否视为松手")]
	public bool releaseOnExit = false;

	public bool IsPressed { get; private set; }

	public void OnPointerDown(PointerEventData e)
	{
		if (!IsPressed)
		{
			IsPressed = true;
			UnityEvent val = onDown;
			if (val != null)
			{
				val.Invoke();
			}
		}
	}

	public void OnPointerUp(PointerEventData e)
	{
		if (IsPressed)
		{
			IsPressed = false;
			UnityEvent val = onUp;
			if (val != null)
			{
				val.Invoke();
			}
		}
	}

	public void OnPointerExit(PointerEventData e)
	{
		if (releaseOnExit && IsPressed)
		{
			IsPressed = false;
			UnityEvent val = onUp;
			if (val != null)
			{
				val.Invoke();
			}
		}
	}

	private void OnDisable()
	{
		if (IsPressed)
		{
			IsPressed = false;
			UnityEvent val = onUp;
			if (val != null)
			{
				val.Invoke();
			}
		}
	}
}
