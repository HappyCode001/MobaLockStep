// 职责：相机平滑跟随
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using UnityEngine;
using Object = UnityEngine.Object;

public class MOBACameraFollow : MonoBehaviour
{
	[Header("目标")]
	[SerializeField]
	private Transform _target;

	[SerializeField]
	private Vector3 _offset = new Vector3(0f, 18f, -12f);

	[Header("阻尼")]
	[SerializeField]
	private float _smoothTime = 0.15f;

	private Vector3 _velocity;

	private void LateUpdate()
	{
		if (!((Object)(object)_target == (Object)null))
		{
			Vector3 val = _target.position + _offset;
			((Component)this).transform.position = Vector3.SmoothDamp(((Component)this).transform.position, val, ref _velocity, _smoothTime);
		}
	}

	public void SetTarget(Transform t)
	{
		_target = t;
		_velocity = Vector3.zero;
	}

	public MOBACameraFollow()
	{
	}
}
