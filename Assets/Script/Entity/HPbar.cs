// 职责：血条（uGUI Slider，挂在英雄头顶）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转、头顶偏移提静态字段、补预制体/Canvas/相机判空、删空 Update
using UnityEngine;
using UnityEngine.UI;

public class HPbar : MonoBehaviour
{
	/// <summary>血条 Slider（Start 里从实例化出来的 root 上取）</summary>
	[SerializeField]
	private Slider bar;

	/// <summary>血条预制体（须带 Slider）</summary>
	[SerializeField]
	private GameObject barRootPF;

	/// <summary>运行时实例化出来的血条根节点</summary>
	[SerializeField]
	private GameObject barRoot;

	/// <summary>血条根节点要挂到的 Canvas 变换</summary>
	[SerializeField]
	private Transform barRootTransform;

	/// <summary>血条生成点相对英雄的偏移（世界空间）</summary>
	private static readonly Vector3 BarSpawnOffset = new Vector3(0f, 2f, 0f);

	/// <summary>血条跟随点相对英雄的偏移（世界空间，略高于生成点）</summary>
	private static readonly Vector3 BarFollowOffset = new Vector3(0f, 2.5f, 0f);

	/// <summary>缺件警告只打一次</summary>
	private bool warnedMissingVisual;

	private void Start()
	{
		if (barRootPF == null)
		{
			WarnMissingVisual("血条预制体 barRootPF");
			return;
		}
		barRoot = Instantiate(barRootPF, transform.position + BarSpawnOffset, Quaternion.identity);
		bar = barRoot.GetComponent<Slider>();
		GameObject canvas = GameObject.Find("Canvas");
		if (canvas == null)
		{
			WarnMissingVisual("Canvas");
			return;
		}
		barRootTransform = canvas.transform;
		barRoot.transform.SetParent(barRootTransform);
	}

	private void LateUpdate()
	{
		if (barRoot == null)
		{
			return;
		}
		Camera mainCam = Camera.main;
		if (mainCam == null)
		{
			WarnMissingVisual("Camera.main");
			return;
		}
		barRoot.transform.position = mainCam.WorldToScreenPoint(transform.position + BarFollowOffset);
	}

	/// <summary>设置血条显示值（0~1，由调用方换算）</summary>
	public void SetHP(float hp)
	{
		if (bar == null)
		{
			return;
		}
		bar.value = hp;
	}

	private void WarnMissingVisual(string what)
	{
		if (warnedMissingVisual)
		{
			return;
		}
		warnedMissingVisual = true;
		Debug.LogWarning($"[血条] {name}：{what} 缺失，血条已跳过；逻辑帧不受影响。", this);
	}
}
