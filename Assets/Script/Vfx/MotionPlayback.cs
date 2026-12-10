// 职责：按时间把还原出的 VFX 数据回放成材质参数与 transform 变化（滚动 UV / 摄像机朝向 / 曲线动画 / 材质流动）
using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

namespace LvbuRestore.Motion
{
    /// <summary>Attach decoded VFX data using the original MonoBehaviour PathID (per grade).</summary>
    public sealed class MotionCatalog
    {
        [Serializable] private sealed class Payload
        {
            public int schemaVersion;
            public string grade;
            public MotionRecord[] entries;
        }

        private readonly Dictionary<long, MotionRecord> records = new Dictionary<long, MotionRecord>();
        public int Count => records.Count;

        public static MotionCatalog Load(string dataDirectory, string grade)
        {
            if (grade != "high" && grade != "low")
                throw new ArgumentException("Expected high or low", nameof(grade));
            var path = Path.Combine(dataDirectory, "motion_" + grade + ".json");
            var payload = JsonUtility.FromJson<Payload>(File.ReadAllText(path));
            if (payload == null || payload.schemaVersion != 1 || payload.grade != grade || payload.entries == null)
                throw new InvalidDataException("Invalid motion catalog: " + path);
            var catalog = new MotionCatalog();
            foreach (var record in payload.entries)
                catalog.records.Add(record.pathId, record);
            return catalog;
        }

        /// <remarks>Call in prefab construction after adding the renderer and assigning its material.</remarks>
        public bool Attach(GameObject target, long monoPathId)
        {
            if (target == null || !records.TryGetValue(monoPathId, out var record) || !record.enabled || !record.apply)
                return false;
            var component = target.GetComponent<MotionPlayback>();
            if (component == null)
                component = target.AddComponent<MotionPlayback>();
            component.Append(record);
            return true;
        }
    }

    [Serializable] internal sealed class MotionRecord
    {
        public long pathId;
        public bool enabled, apply;
        public string kind;
        public ScrollData scroll;
        public BillboardData billboard;
        public AnimationData animation;
        public MaterialData material;
    }

    [Serializable] internal sealed class ScrollData
    {
        public float speedX, speedY, tilingX, tilingY;
    }

    [Serializable] internal sealed class BillboardData
    {
        public bool cameraLookAt, fixedObjectUp, fixedStand;
        public int frontAxis;
    }

    [Serializable] internal sealed class AnimationData
    {
        public float delay, duration;
        public bool loop;
        public TrackData[] tracks;
    }

    [Serializable] internal sealed class TrackData
    {
        public int mode, channelMask;
        public float amount;
        public Color colorFrom, colorTo;
        public CurveData curve;
    }

    [Serializable] internal sealed class MaterialData
    {
        public bool flowEnabled;
        public float speedX, speedY, delay, duration, bias, rotation, strength;
        public int candidateTilesX, candidateTilesY;
        public CurveData curve;
    }

    [Serializable] internal sealed class CurveData
    {
        public CurveKey[] keys;
        // These are old native infinity mode numbers, not UnityEngine.WrapMode values.
        public int preInfinity, postInfinity;
        [NonSerialized] private AnimationCurve runtime;

        public float Evaluate(float time, float fallback = 0f)
        {
            if (keys == null || keys.Length == 0)
                return fallback;
            if (runtime == null)
            {
                var converted = new Keyframe[keys.Length];
                for (int i = 0; i < converted.Length; ++i)
                {
                    var k = keys[i];
                    converted[i] = new Keyframe(k.time, k.value, Tangent(k.inTangent), Tangent(k.outTangent));
                }
                runtime = new AnimationCurve(converted) { preWrapMode = WrapMode.ClampForever, postWrapMode = WrapMode.ClampForever };
            }
            return runtime.Evaluate(time);
        }

        private static float Tangent(float value) => Mathf.Abs(value) >= 1e30f ? Mathf.Sign(value) * float.PositiveInfinity : value;
    }

    [Serializable] internal struct CurveKey
    {
        public float time, value, inTangent, outTangent;
    }

    [DisallowMultipleComponent, AddComponentMenu("Lvbu Restore/VFX Motion Playback"), DefaultExecutionOrder(100)]
    public sealed class MotionPlayback : MonoBehaviour
    {
        private static readonly int MainTex = Shader.PropertyToID("_MainTex");
        private static readonly int MainSt = Shader.PropertyToID("_MainTex_ST");
        private static readonly int MainUv = Shader.PropertyToID("_UVParam");
        private static readonly int MainColor = Shader.PropertyToID("_Color");
        private static readonly int Alpha = Shader.PropertyToID("_AlphaCtrl");
        private static readonly int FlowUv = Shader.PropertyToID("_FlowUVParam");
        private static readonly int FlowRotate = Shader.PropertyToID("_FlowRotate");

        [SerializeField] private List<MotionRecord> motions = new List<MotionRecord>();

        private sealed class Slot
        {
            public Renderer renderer;
            public int index;
            public Material material;
            public MaterialPropertyBlock original = new MaterialPropertyBlock();
            public MaterialPropertyBlock block = new MaterialPropertyBlock();
        }

        private bool captured;
        private Vector3 startPosition, startScale;
        private Quaternion startRotation;
        private Slot[] slots;
        private double startTime;
        private bool changesPosition, changesRotation, changesScale;

        public int SourceComponentCount => motions.Count;

        internal void Append(MotionRecord record)
        {
            foreach (var motion in motions)
                if (motion.pathId == record.pathId)
                    return;
            motions.Add(record);
            // The five observed 2x2 / 3x3 authored sheets have native UV off: fall back to per-particle lifetime playback (original FPS not stored).
            if (record.kind == "EffectMaterialScript" && record.material != null && record.material.candidateTilesX > 1
                && TryGetComponent<ParticleSystem>(out var particles))
            {
                var sheet = particles.textureSheetAnimation;
                if (!sheet.enabled)
                {
                    sheet.mode = ParticleSystemAnimationMode.Grid;
                    sheet.numTilesX = record.material.candidateTilesX;
                    sheet.numTilesY = record.material.candidateTilesY;
                    sheet.animation = ParticleSystemAnimationType.WholeSheet;
                    sheet.timeMode = ParticleSystemAnimationTimeMode.Lifetime;
                    sheet.cycleCount = 1;
                    sheet.frameOverTime = new ParticleSystem.MinMaxCurve(1f, AnimationCurve.Linear(0f, 0f, 1f, 1f));
                    sheet.enabled = true;
                }
            }
        }

        private void OnEnable() => startTime = Time.timeAsDouble;
        private void LateUpdate() => Sample((float)(Time.timeAsDouble - startTime), Camera.main);

        private void Capture()
        {
            startPosition = transform.localPosition;
            startScale = transform.localScale;
            startRotation = transform.localRotation;
            var list = new List<Slot>();
            foreach (var renderer in GetComponents<Renderer>())
            {
                var materials = renderer.sharedMaterials;
                for (int i = 0; i < materials.Length; ++i)
                {
                    var material = materials[i];
                    if (material == null) continue;
                    var slot = new Slot { renderer = renderer, material = material, index = i };
                    renderer.GetPropertyBlock(slot.original, i);
                    list.Add(slot);
                }
            }
            slots = list.ToArray();
            captured = true;
        }

        private void OnDisable() => ResetSample();

        public void ResetSample()
        {
            if (!captured) return;
            if (changesPosition) transform.localPosition = startPosition;
            if (changesScale) transform.localScale = startScale;
            if (changesRotation) transform.localRotation = startRotation;
            foreach (var slot in slots)
                if (slot.renderer != null)
                    slot.renderer.SetPropertyBlock(slot.original.isEmpty ? null : slot.original, slot.index);
            changesPosition = changesScale = changesRotation = false;
            captured = false;
        }

        /// <summary>Scrub a restored effect instance without advancing or spawning its native particles.</summary>
        public static int SampleHierarchy(GameObject root, float elapsedSeconds, Camera camera = null)
        {
            if (root == null) throw new ArgumentNullException(nameof(root));
            if (camera == null) camera = Camera.main;
            int count = 0;
            foreach (var motion in root.GetComponentsInChildren<MotionPlayback>(false))
            {
                if (!motion.enabled) continue;
                motion.Sample(elapsedSeconds, camera);
                count += motion.SourceComponentCount;
            }
            return count;
        }

        /// <summary>Evaluate from authored baseline; inputs can move backward for frame scrubbing.</summary>
        public void Sample(float elapsedSeconds, Camera camera = null)
        {
            if (!captured) Capture();
            elapsedSeconds = Mathf.Max(0f, elapsedSeconds);
            var position = startPosition;
            var scale = Vector3.one;
            var euler = Vector3.zero;
            var displayColor = Color.white;
            float alpha = 1f;
            bool useColor = false, useAlpha = false, beforeStart = false;
            ScrollData scroll = null;
            BillboardData billboard = null;
            MaterialData flow = null;
            foreach (var motion in motions)
            {
                // JsonUtility can materialize defaults for missing nested objects; choose by kind.
                switch (motion.kind)
                {
                    case "NcUvAnimation": scroll = motion.scroll; break;
                    case "NcBillboard": billboard = motion.billboard; break;
                    case "EffectMaterialScript": flow = motion.material; break;
                    case "NcCurveAnimation":
                        var animation = motion.animation;
                        if (animation?.tracks == null) break;
                        if (elapsedSeconds < animation.delay) beforeStart = true;
                        float t = Mathf.Max(0f, elapsedSeconds - animation.delay) / Mathf.Max(0.0001f, animation.duration);
                        t = animation.loop ? Mathf.Repeat(t, 1f) : Mathf.Clamp01(t);
                        foreach (var track in animation.tracks)
                        {
                            var value = track.curve.Evaluate(t) * track.amount;
                            var axis = new Vector3((track.channelMask & 1) != 0 ? value : 0f,
                                (track.channelMask & 2) != 0 ? value : 0f, (track.channelMask & 4) != 0 ? value : 0f);
                            switch (track.mode)
                            {
                                case 1: position += axis; changesPosition = true; break;
                                case 2: euler += axis; changesRotation = true; break;
                                case 3: scale = Vector3.Scale(scale, Vector3.one + axis); changesScale = true; break;
                                case 4:
                                    displayColor *= MaskColor(track, value);
                                    useColor = true;
                                    break;
                                case 6:
                                    alpha *= MaskColor(track, value).a;
                                    useAlpha = true;
                                    break;
                            }
                        }
                        break;
                }
            }
            if (changesPosition) transform.localPosition = position;
            if (changesScale) transform.localScale = Vector3.Scale(startScale, scale);
            if (changesRotation || billboard != null)
                transform.localRotation = startRotation * Quaternion.Euler(euler);
            if (billboard != null)
            {
                if (camera == null) camera = Camera.main;
                if (camera != null && TryFaceCamera(billboard, camera, euler))
                    changesRotation = true;
            }
            if (beforeStart) { alpha = 0f; useAlpha = true; }
            if (useColor || useAlpha || scroll != null || flow != null)
                foreach (var slot in slots)
                    ApplyMaterial(slot, scroll, flow, elapsedSeconds, displayColor, alpha, useColor, useAlpha);
        }

        private static Color MaskColor(TrackData track, float value)
        {
            var part = Color.LerpUnclamped(track.colorFrom, track.colorTo, value);
            int mask = track.channelMask;
            return new Color((mask & 1) != 0 ? part.r : 1f, (mask & 2) != 0 ? part.g : 1f,
                (mask & 4) != 0 ? part.b : 1f, (mask & 8) != 0 ? Mathf.Clamp01(part.a) : 1f);
        }

        private bool TryFaceCamera(BillboardData data, Camera camera, Vector3 euler)
        {
            var cam = camera.transform;
            var forward = data.cameraLookAt ? cam.position - transform.position : -cam.forward;
            var up = data.fixedObjectUp ? transform.up : cam.up;
            if (forward.sqrMagnitude < 1e-8f || Vector3.Cross(forward, up).sqrMagnitude < 1e-8f)
                return false;
            var rotation = Quaternion.LookRotation(forward, up);
            if (data.frontAxis == 1) rotation *= Quaternion.Euler(0f, 180f, 0f);
            if (data.fixedStand)
            {
                var worldEuler = rotation.eulerAngles;
                rotation = Quaternion.Euler(0f, worldEuler.y, worldEuler.z);
            }
            transform.rotation = rotation * Quaternion.Euler(euler);
            return true;
        }

        private static void ApplyMaterial(Slot slot, ScrollData scroll, MaterialData flow, float elapsed,
            Color displayColor, float alpha, bool useColor, bool useAlpha)
        {
            if (slot.renderer == null || slot.material == null) return;
            var mat = slot.material;
            var block = slot.block;
            slot.renderer.GetPropertyBlock(block, slot.index);
            if (block.isEmpty) slot.renderer.GetPropertyBlock(block);
            if (scroll != null && mat.HasProperty(MainTex))
            {
                // NcUvAnimation animates the texture's ST; EffectMaterialScript uses separate shader vectors.
                var scale = mat.GetTextureScale(MainTex);
                var offset = mat.GetTextureOffset(MainTex);
                block.SetVector(MainSt, new Vector4(scale.x * scroll.tilingX, scale.y * scroll.tilingY,
                    offset.x + elapsed * scroll.speedX, offset.y + elapsed * scroll.speedY));
            }
            if (flow != null)
            {
                float t = Mathf.Max(0f, elapsed - flow.delay);
                if (flow.flowEnabled && mat.HasProperty(FlowUv))
                {
                    float weight = flow.curve.Evaluate(Mathf.Clamp01(t / Mathf.Max(0.0001f, flow.duration)), 1f);
                    var baseUv = mat.GetVector(FlowUv);
                    block.SetVector(FlowUv, new Vector4(baseUv.x + t * flow.speedX, baseUv.y + t * flow.speedY,
                        flow.strength * weight, flow.bias));
                    if (mat.HasProperty(FlowRotate)) block.SetFloat(FlowRotate, flow.rotation);
                }
                else if (mat.HasProperty(MainUv) && (flow.speedX != 0f || flow.speedY != 0f))
                {
                    var uv = mat.GetVector(MainUv);
                    uv.x += t * flow.speedX;
                    uv.y += t * flow.speedY;
                    block.SetVector(MainUv, uv);
                }
            }
            if (useAlpha && mat.HasProperty(Alpha)) block.SetFloat(Alpha, mat.GetFloat(Alpha) * alpha);
            if (mat.HasProperty(MainColor) && (useColor || (useAlpha && !mat.HasProperty(Alpha))))
            {
                var color = mat.GetColor(MainColor) * displayColor;
                if (useAlpha && !mat.HasProperty(Alpha)) color.a *= alpha;
                block.SetColor(MainColor, color);
            }
            slot.renderer.SetPropertyBlock(block, slot.index);
        }
    }
}
