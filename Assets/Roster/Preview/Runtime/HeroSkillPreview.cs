using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace RosterRestoredVfx
{
    [Serializable] public class StageDef
    {
        public float time;
        public string key;
        public int anchor;          // 0 caster, 1 target
        public bool attach;
        public float life = 1f;
        public string anim;
    }

    [Serializable] public class SkillDef
    {
        public string name;
        public float duration = 1f;
        public string sound;
        public List<StageDef> stages = new List<StageDef>();
    }

    [Serializable] public class AudioMap
    {
        public string attack;
        public string A;
        public string B;
        public string C;
        public string voice;
        public string alt;
    }

    [Serializable] public class HeroDefinition
    {
        public string asset;
        public string name;
        public string prefix;
        public List<string> models = new List<string>();
        public AudioMap audio = new AudioMap();
        public SkillDef attack;
        public List<SkillDef> skills = new List<SkillDef>();
    }

    [Serializable] public sealed class RosterEntry { public string key; public GameObject prefab; }

    [Serializable] public class HeroManifest
    {
        public List<HeroDefinition> heroes = new List<HeroDefinition>();
    }

    [DisallowMultipleComponent]
    public sealed class HeroSkillPreview : MonoBehaviour
    {
        public HeroDefinition hero;
        [HideInInspector] public List<RosterEntry> highCatalog = new List<RosterEntry>();
        [HideInInspector] public List<RosterEntry> lowCatalog = new List<RosterEntry>();
        public List<GameObject> modelPrefabs = new List<GameObject>();
        public AudioSource audioSource;
        public AudioClip soundAttack;
        public AudioClip soundA;
        public AudioClip soundB;
        public AudioClip soundC;
        public AudioClip voice;
        public AudioClip altVoice;

        [Header("Stage")]
        public Transform castFrom;
        public Transform target;
        public Transform attackerPreview;
        public Animation attackerAnimation;
        [HideInInspector] public GameObject initialPreviewModel;
        public float hitHeight = 1.15f;

        public int skin;             // 0 original, 1 alt
        public int quality;          // 0 high, 1 low
        public bool showDemoHit;

        int modelIndex;
        GameObject currentModel;
        Coroutine sequence;
        Coroutine shake;
        Camera shakeCamera;
        Vector3 shakeBase;
        bool shaking;
        int currentSkill;
        string lastClip;
        bool idleActive;
        bool animationBound;
        string missingClip;
        string status = "Ready.";
        string filter = "";
        Vector2 scroll;
        bool showPanel = true;
        readonly List<GameObject> live = new List<GameObject>();
        readonly List<float> expires = new List<float>();

        public int CurrentSkill => currentSkill;
        public bool IsAttack => currentSkill == 4;
        public bool HasAttack => hero != null && hero.attack != null && hero.attack.stages != null && hero.attack.stages.Count > 0;
        public string CurrentAnimation => lastClip;
        public string MissingClip => missingClip;
        public bool AnimationPlayed => !string.IsNullOrEmpty(lastClip) && string.IsNullOrEmpty(missingClip);
        public Transform LastAttachedParent { get; private set; }
        public string Status => status;

        static readonly string[] SkillLabels = { "Skill 1", "Skill 2", "Skill 3" };
        const string SearchControl = "RosterVfxFilter";

        public static string Suffix(int skin) => skin == 0 ? "" : "_pifu01";

        void Start()
        {
            currentModel = initialPreviewModel;
            RefreshModel();
            ResetCaster();
        }

        void OnDisable() { if (Application.isPlaying) StopPreview(); }

        void Update()
        {
            RefreshModel();
            if (attackerAnimation && !attackerAnimation.isPlaying) PlayIdle();
            for (int i = live.Count - 1; i >= 0; i--)
            {
                if (!live[i] || Time.time >= expires[i])
                {
                    Retire(live[i]); live.RemoveAt(i); expires.RemoveAt(i);
                }
            }
        }

        public GameObject FindPrefab(string key)
        {
            var catalog = quality == 0 ? highCatalog : lowCatalog;
            foreach (var e in catalog)
            {
                if (e == null || !e.prefab) continue;
                if (string.Equals(e.key, key + Suffix(skin), StringComparison.OrdinalIgnoreCase)) return e.prefab;
                if (string.Equals(e.key, key, StringComparison.OrdinalIgnoreCase)) return e.prefab;
            }
            return null;
        }

        void RefreshModel()
        {
            if (!attackerPreview || modelPrefabs.Count < 4) return;
            int i = skin * 2 + quality;
            if (i >= modelPrefabs.Count || !modelPrefabs[i]) i = skin * 2;
            if (!modelPrefabs[i]) return;
            if (!(currentModel && modelIndex == i))
            {
                if (currentModel) { currentModel.SetActive(false); Destroy(currentModel); }
                currentModel = Instantiate(modelPrefabs[i], attackerPreview, false);
                currentModel.transform.localPosition = Vector3.zero;
                currentModel.transform.localRotation = Quaternion.identity;
                foreach (var c in currentModel.GetComponentsInChildren<Collider>(true)) c.enabled = false;
                modelIndex = i;
                animationBound = false;
            }
            if (!animationBound && currentModel)
            {
                var animator = currentModel.GetComponentInChildren<Animation>(true);
                if (animator)
                {
                    attackerAnimation = animator;
                    attackerAnimation.playAutomatically = false;
                    attackerAnimation.cullingType = AnimationCullingType.AlwaysAnimate;
                    attackerAnimation.Stop();
                    animationBound = true;
                    idleActive = false;
                    PlayIdle();
                }
            }
        }

        Animation AnimationFor(string clipName)
        {
            if (!currentModel) return null;
            var list = currentModel.GetComponentsInChildren<Animation>(true);
            if (attackerAnimation && ResolveClip(attackerAnimation, clipName)) return attackerAnimation;
            foreach (var a in list) if (ResolveClip(a, clipName)) return a;
            return null;
        }

        public void PlaySkill(int index)
        {
            if (!Application.isPlaying || hero == null || index < 0 || index >= hero.skills.Count) return;
            StopPreview();
            currentSkill = index + 1;
            sequence = StartCoroutine(Run(hero.skills[index]));
        }

        /// <summary>普攻：源 SkillFlow 里是 NormalAttack + RandomSelect 的三段连击，这里固定播第 1 段。</summary>
        public void PlayAttack()
        {
            if (!Application.isPlaying || !HasAttack) return;
            StopPreview();
            currentSkill = 4;
            sequence = StartCoroutine(Run(hero.attack));
        }

        IEnumerator Run(SkillDef skill)
        {
            PlaceCaster();
            PlayAudio(skill.sound);
            status = hero.name + " / " + skill.name + ": start";
            var stages = new List<StageDef>(skill.stages);
            stages.Sort((a, b) => a.time.CompareTo(b.time));
            float elapsed = 0f;
            foreach (var stage in stages)
            {
                float wait = Mathf.Max(0f, stage.time - elapsed);
                if (wait > 0f) { yield return new WaitForSeconds(wait); elapsed += wait; }
                if (!string.IsNullOrEmpty(stage.anim)) PlayClip(stage.anim);
                if (stage.anchor == 1) PlaceCaster(TargetPosition);
                if (string.IsNullOrEmpty(stage.key)) continue;
                var prefab = FindPrefab(stage.key);
                if (!prefab) { status = hero.name + " / " + skill.name + ": missing " + stage.key; continue; }
                if (stage.attach) SpawnAttached(prefab, stage.life);
                else Spawn(prefab, stage.anchor == 1 ? TargetPosition : CasterPosition, stage.life);
                if (showDemoHit && stage.anchor == 1) SpawnHit(stage.anchor == 1 ? TargetPosition : CasterPosition);
            }
            float remain = Mathf.Max(0f, skill.duration - elapsed);
            if (remain > 0f) yield return new WaitForSeconds(remain);
            status = hero.name + " / " + skill.name + ": finished";
            sequence = null;
        }

        void PlayAudio(string slot)
        {
            if (!audioSource) return;
            var clip = slot == "attack" ? soundAttack
                : slot == "A" ? soundA : slot == "B" ? soundB : slot == "C" ? soundC : null;
            if (clip) audioSource.PlayOneShot(clip);
            var v = skin == 1 && altVoice ? altVoice : voice;
            if (v) audioSource.PlayOneShot(v);
        }

        static string NormalizeClipName(string n)
        {
            if (string.IsNullOrEmpty(n)) return "";
            int i = 0;
            while (i < n.Length && char.IsDigit(n[i])) i++;
            if (i > 0 && i < n.Length && n[i] == '_') n = n.Substring(i + 1);
            return n.Trim().ToLowerInvariant();
        }

        static AnimationClip ResolveClip(Animation a, string name)
        {
            if (!a || string.IsNullOrEmpty(name)) return null;
            var direct = a.GetClip(name);
            if (direct) return direct;
            var want = NormalizeClipName(name);
            foreach (AnimationState st in a)
            {
                if (st == null || !st.clip) continue;
                if (NormalizeClipName(st.name) == want || NormalizeClipName(st.clip.name) == want) return st.clip;
            }
            return null;
        }

        void PlayIdle()
        {
            if (!attackerAnimation || idleActive) return;
            var clip = ResolveClip(attackerAnimation, "idle01");
            if (!clip) { idleActive = true; return; }
            var state = attackerAnimation[clip.name];
            if (state != null) state.wrapMode = WrapMode.Loop;
            attackerAnimation.Play(clip.name);
            idleActive = true;
        }

        void PlayClip(string name)
        {
            var animator = AnimationFor(name);
            if (!animator) { missingClip = name; status = status + " (missing clip " + name + ")"; return; }
            attackerAnimation = animator;
            var clip = ResolveClip(animator, name);
            var state = animator[clip.name];
            if (state != null) state.wrapMode = WrapMode.Once;
            idleActive = false;
            animator.Stop();
            animator.Play(clip.name);
            lastClip = clip.name;
            missingClip = null;
        }

        public void StopPreview()
        {
            if (sequence != null) { StopCoroutine(sequence); sequence = null; }
            if (shake != null) { StopCoroutine(shake); shake = null; }
            RestoreShake();
            currentSkill = 0; lastClip = ""; missingClip = null; idleActive = false; LastAttachedParent = null;
            foreach (var go in live) Retire(go);
            live.Clear(); expires.Clear();
            if (audioSource) audioSource.Stop();
            if (attackerAnimation) attackerAnimation.Stop();
            ResetCaster();
            status = "Stopped / reset.";
        }

        Vector3 CasterPosition => castFrom ? castFrom.position : transform.position + new Vector3(-3f, 0f, -1f);
        Vector3 TargetPosition => target ? target.position : transform.position;
        Quaternion TargetRotation => target ? target.rotation : transform.rotation;
        Quaternion CasterRotation
        {
            get
            {
                var d = TargetPosition - CasterPosition; d.y = 0f;
                return d.sqrMagnitude > .001f ? Quaternion.LookRotation(d.normalized, Vector3.up) : TargetRotation;
            }
        }

        void PlaceCaster() => PlaceCaster(CasterPosition);
        void PlaceCaster(Vector3 position)
        {
            if (attackerPreview) attackerPreview.SetPositionAndRotation(position, CasterRotation);
        }
        void ResetCaster() { if (attackerPreview && castFrom) attackerPreview.SetPositionAndRotation(castFrom.position, castFrom.rotation); }

        void SpawnHit(Vector3 pos)
        {
            var hit = FindPrefab("luxifa_attack01_hit");
            if (hit) Spawn(hit, pos + Vector3.up * hitHeight, 0.8f);
        }

        GameObject Spawn(GameObject prefab, Vector3 position, float seconds)
        {
            var t = prefab.transform;
            var go = Instantiate(prefab, position + TargetRotation * t.localPosition, TargetRotation * t.localRotation);
            return Initialize(go, prefab.name, seconds);
        }

        GameObject SpawnAttached(GameObject prefab, float seconds)
        {
            Transform parent = attackerPreview ? attackerPreview : transform;
            var go = Instantiate(prefab, parent, false);
            go.transform.localPosition = Vector3.zero;
            go.transform.localRotation = Quaternion.identity;
            LastAttachedParent = parent;
            return Initialize(go, prefab.name, seconds);
        }

        GameObject Initialize(GameObject go, string sourceName, float seconds)
        {
            if (!go.activeSelf) go.SetActive(true);
            go.name = sourceName + " [Roster Preview]";
            foreach (var c in go.GetComponentsInChildren<Collider>(true)) c.enabled = false;
            foreach (var n in go.GetComponentsInChildren<UnityEngine.AI.NavMeshObstacle>(true)) n.enabled = false;
            foreach (var p in go.GetComponentsInChildren<ParticleSystem>(false)) if (!p.isPlaying) p.Play(false);
            foreach (var a in go.GetComponentsInChildren<Animation>(false)) if (!a.isPlaying && a.clip) a.Play();
            live.Add(go); expires.Add(Time.time + Mathf.Max(0.05f, seconds));
            return go;
        }

        static void Retire(GameObject go) { if (!go) return; go.SetActive(false); Destroy(go); }

        void OnGUI()
        {
            if (!Application.isPlaying || hero == null) return;
            var e = Event.current;
            if (e.type == EventType.KeyDown && GUI.GetNameOfFocusedControl() != SearchControl)
            {
                switch (e.keyCode)
                {
                    case KeyCode.Alpha1: PlaySkill(0); e.Use(); break;
                    case KeyCode.Alpha2: PlaySkill(1); e.Use(); break;
                    case KeyCode.Alpha3: PlaySkill(2); e.Use(); break;
                    case KeyCode.Alpha4: PlayAttack(); e.Use(); break;
                    case KeyCode.R: StopPreview(); e.Use(); break;
                    case KeyCode.Tab: showPanel = !showPanel; e.Use(); break;
                }
            }
            if (!showPanel) { if (GUI.Button(new Rect(12, 12, 130, 26), "Controls (Tab)")) showPanel = true; return; }
            float w = Mathf.Min(360f, Screen.width - 24f), h = Mathf.Min(520f, Screen.height - 24f);
            if (w < 120f || h < 150f) return;
            GUILayout.BeginArea(new Rect(12, 12, w, h), GUI.skin.box);
            GUILayout.BeginHorizontal();
            GUILayout.Label(hero.name.ToUpperInvariant() + " / VFX");
            if (GUILayout.Button("Hide", GUILayout.Width(54))) showPanel = false;
            GUILayout.EndHorizontal();
            quality = GUILayout.Toolbar(quality, new[] { "High", "Low" });
            skin = GUILayout.Toolbar(skin, new[] { "Original", "Skin 2" });
            GUILayout.BeginHorizontal();
            if (HasAttack && GUILayout.Button("Attack (4)")) PlayAttack();
            for (int i = 0; i < hero.skills.Count && i < 3; i++)
                if (GUILayout.Button(SkillLabels[i] + " (" + (i + 1) + ")")) PlaySkill(i);
            GUILayout.EndHorizontal();
            if (GUILayout.Button("Reset (R)")) StopPreview();
            GUILayout.Label(status);
            GUILayout.Label("Catalog " + (quality == 0 ? highCatalog.Count : lowCatalog.Count));
            GUI.SetNextControlName(SearchControl);
            filter = GUILayout.TextField(filter ?? "");
            scroll = GUILayout.BeginScrollView(scroll);
            foreach (var entry in quality == 0 ? highCatalog : lowCatalog)
            {
                if (entry == null || !entry.prefab || entry.key == null) continue;
                if (!string.IsNullOrWhiteSpace(filter) && entry.key.IndexOf(filter.Trim(), StringComparison.OrdinalIgnoreCase) < 0) continue;
                if (GUILayout.Button(entry.key)) { StopPreview(); Spawn(entry.prefab, TargetPosition, 5f); status = "Single: " + entry.key; }
            }
            GUILayout.EndScrollView();
            GUILayout.EndArea();
        }

        IEnumerator Shake(float amplitude, float duration)
        {
            var cam = Camera.main; if (!cam) yield break;
            shakeCamera = cam; shakeBase = cam.transform.localPosition; shaking = true;
            float t = 0f;
            while (t < duration)
            {
                t += Time.deltaTime;
                float d = 1f - Mathf.Clamp01(t / duration);
                cam.transform.localPosition = shakeBase + new Vector3((Mathf.PerlinNoise(Time.time * 37f, .3f) * 2f - 1f) * amplitude * d, (Mathf.PerlinNoise(.5f, Time.time * 41f) * 2f - 1f) * amplitude * d, 0f);
                yield return null;
            }
            RestoreShake();
        }
        void RestoreShake()
        {
            if (!shaking) return;
            shaking = false;
            if (shakeCamera) shakeCamera.transform.localPosition = shakeBase;
            shakeCamera = null;
        }
    }
}
