// 职责：血条（uGUI Slider，挂在英雄头顶）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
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
		barRoot.transform.position = Camera.main.WorldToScreenPoint(((Component)this).transform.position + new Vector3(0f, 2.5f, 0f));
	}

	public void SetHP(float hp)
	{
		bar.value = hp;
	}
}
