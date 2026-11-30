// 职责：Animator 访问器：缓存 animator 引用，统一参数/触发器访问
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
using UnityEngine;

public class AnimatorContror : MonoBehaviour
{
	public Animator animator;

	private void Awake()
	{
		animator = ((Component)this).GetComponentInChildren<Animator>();
	}

	private void Start()
	{
		animator.speed = 1f;
	}

	private void Update()
	{
	}

	public void ATKPlay(int combocount)
	{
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

	public void Aplly(inputAction input)
	{
		if (input.horizontal != 0f || input.vertical != 0f)
		{
			animator.SetBool("run", true);
		}
		else
		{
			animator.SetBool("run", false);
		}
		if (input.attack)
		{
			animator.SetTrigger("at");
		}
	}
}
