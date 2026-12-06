// 职责：相机平滑跟随
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译 Object 强转、删空构造函数、局部变量改名（SmoothDamp 参数原样保留）
using UnityEngine;

[DefaultExecutionOrder(-100)]
public class MOBACameraFollow : MonoBehaviour
{
	/// <summary>跟随目标（英雄 transform）</summary>
	[Header("目标")]
	[SerializeField]
	private Transform _target;

	/// <summary>相对目标的固定偏移</summary>
	[SerializeField]
	private Vector3 _offset = new Vector3(0f, 18f, -12f);

	/// <summary>SmoothDamp 阻尼时间（不要改，手感相关）</summary>
	[Header("阻尼")]
	[SerializeField]
	private float _smoothTime = 0.15f;

	/// <summary>SmoothDamp 的速度缓存</summary>
	private Vector3 _velocity;

	private void LateUpdate()
	{
		if (_target == null)
		{
			return;
		}
		Vector3 targetPosition = _target.position + _offset;
		transform.position = Vector3.SmoothDamp(transform.position, targetPosition, ref _velocity, _smoothTime);
	}

	/// <summary>切换跟随目标并清空速度缓存</summary>
	public void SetTarget(Transform t)
	{
		_target = t;
		_velocity = Vector3.zero;
	}
}
