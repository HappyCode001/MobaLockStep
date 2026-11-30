// 职责：同步对象基类（Body/HP 等）
// ★ [恢复] 反编译恢复（2026-11-30），人工整理：清理 IL 注释、补职责注释
// ◇ [优化] 2026-11-30：补注释，空实现保留（子类 Hero 重写）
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
