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
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		//IL_003b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0048: Unknown result type (might be due to invalid IL or missing references)
		if (!((Object)(object)_target == (Object)null))
		{
			Vector3 val = _target.position + _offset;
			((Component)this).transform.position = Vector3.SmoothDamp(((Component)this).transform.position, val, ref _velocity, _smoothTime);
		}
	}

	public void SetTarget(Transform t)
	{
		//IL_0009: Unknown result type (might be due to invalid IL or missing references)
		//IL_000e: Unknown result type (might be due to invalid IL or missing references)
		_target = t;
		_velocity = Vector3.zero;
	}

	public MOBACameraFollow()
	{
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
	}
}
