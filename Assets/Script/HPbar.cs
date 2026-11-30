using UnityEngine;
using UnityEngine.UI;

public class HPbar : MonoBehaviour
{
	[SerializeField]
	private Slider bar;

	[SerializeField]
	private GameObject barRootPF;

	[SerializeField]
	private GameObject barRoot;

	[SerializeField]
	private Transform barRootTransform;

	private void Start()
	{
		//IL_000e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_0027: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		barRoot = Object.Instantiate<GameObject>(barRootPF, ((Component)this).transform.position + new Vector3(0f, 2f, 0f), Quaternion.identity);
		bar = barRoot.GetComponent<Slider>();
		barRootTransform = GameObject.Find("Canvas").transform;
		barRoot.transform.SetParent(barRootTransform);
	}

	private void Update()
	{
	}

	private void LateUpdate()
	{
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_002b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		barRoot.transform.position = Camera.main.WorldToScreenPoint(((Component)this).transform.position + new Vector3(0f, 2.5f, 0f));
	}

	public void SetHP(float hp)
	{
		bar.value = hp;
	}
}
