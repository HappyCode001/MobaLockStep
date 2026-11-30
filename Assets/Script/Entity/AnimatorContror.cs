// 职责：Animator 访问器：缓存 animator 引用，统一参数/触发器访问
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：去反编译强转、补 animator 判空、简化 run 判定、删空 Update
using UnityEngine;

public class AnimatorContror : MonoBehaviour
{
	/// <summary>模型上的 Animator（Awake 时从子物体缓存）</summary>
	public Animator animator;

	/// <summary>缺 Animator 的警告只打一次</summary>
	private bool warnedMissingAnimator;

	private void Awake()
	{
		animator = GetComponentInChildren<Animator>();
	}

	private void Start()
	{
		if (animator == null)
		{
			WarnMissingAnimator();
			return;
		}
		animator.speed = 1f;
	}

	/// <summary>按连击段数播普攻（1/2/3 → a1/a2/a3）</summary>
	public void ATKPlay(int combocount)
	{
		if (animator == null)
		{
			WarnMissingAnimator();
			return;
		}
		switch (combocount)
		{
		case 1:
			animator.SetTrigger("a1");
			break;
		case 2:
			animator.SetTrigger("a2");
			break;
		case 3:
			animator.SetTrigger("a3");
			break;
		}
	}

	/// <summary>按输入刷新 run 状态与普攻触发器</summary>
	public void Aplly(inputAction input)
	{
		if (animator == null)
		{
			WarnMissingAnimator();
			return;
		}
		animator.SetBool("run", input.horizontal != 0f || input.vertical != 0f);
		if (input.attack)
		{
			animator.SetTrigger("at");
		}
	}

	private void WarnMissingAnimator()
	{
		if (warnedMissingAnimator)
		{
			return;
		}
		warnedMissingAnimator = true;
		Debug.LogWarning($"[动画] {name}：没找到 Animator，动画调用已跳过；逻辑帧不受影响。", this);
	}
}
