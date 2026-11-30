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
