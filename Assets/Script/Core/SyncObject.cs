// 职责：同步对象基类（Body/HP 等）
using UnityEngine;

/// <summary>同步对象基类：逻辑帧路径上可被攻击的单位。</summary>
public class SyncObject : MonoBehaviour
{
	/// <summary>受击入口：基类不做事，由 <see cref="Hero"/> 重写（扣血 + 血条 + 死亡）。</summary>
	public virtual void TakeDamage(int damage)
	{
		// 基类默认不处理，Hero 重写。
	}
}
