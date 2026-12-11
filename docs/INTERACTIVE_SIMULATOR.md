# PravaGO Traffic Lab and Drive 3D

Status: **Phase 0, v0.1** (2026-12-11).
- **Traffic Lab** (interactive theory scenarios) — P1, Phase 7, **required before the commercial launch** (D-DS-6).
- **Drive 3D** (practical driving simulator) — P2, separate track; must not delay the core MVP.

## 1. Traffic Lab — goals
Teach priority rules, traffic lights, signs, controller gestures and driving order through short interactive scenes in the approved visual style (top-down, 3D-style rendering as in reference screen S7). Each scenario ends with a replay and a reviewed explanation with rule citations.

## 2. Scenario engine (data-driven)
- Rendering: Flutter `CustomPainter` + pre-rendered original 3D-style sprites (WebP) for vehicles, roads, signs; optional **Flame** (2D game engine for Flutter, MIT) if animation complexity requires it — decided in a Phase 7 spike. No WebViews, no native game engine for Traffic Lab.
- Scenario = versioned JSON document shipped in content packs:
```json
{
  "id": "TL-INT-0007", "revision": 3, "type": "driving_order",
  "map": {"template": "cross_4way", "lanes": {...}, "signs": [{"code": "2.4", "pos": "N"}], "lights": null},
  "actors": [{"id": "car_a", "kind": "car", "path": "S->N"}, {"id": "car_b", "kind": "car", "path": "E->W"}],
  "controller": null,
  "question": {"kind": "order", "prompt_key": "tl.order.prompt"},
  "answer": {"order": ["car_b", "car_a"]},
  "explanation_ref": "explanation revision id",
  "rule_refs": ["VM172/2022 Annex 1, item …"],
  "review": {"instructor_id": "…", "reviewed_at": "…"}
}
```
- Question kinds: choose direction, choose driving order (drag), tap the vehicle that goes first, identify the controller signal, choose allowed maneuver.
- Engine features: deterministic animation timeline, replay (step / slow-motion), highlight of the relevant sign or light, accessibility (all info also available as text; reduced-motion mode shows steps as frames).
- Authoring: JSON edited through Django Admin with a preview (Flutter Web build of the renderer) — P1; until then, JSON files reviewed in Git.

## 3. Review and accuracy
- Every scenario requires review by a **qualified driving instructor** (role `scenario_reviewer`), with rule references to VM 172/2022 clauses. Four-eyes rule as for questions.
- Scenarios are re-queued for review when a cited clause changes (rule-update monitoring).
- No scenario claims to be an official exam item.

## 4. Performance budget (reference low-end device)
- ≥ 55 fps during animation, ≤ 50 MB extra memory, scene load ≤ 300 ms, sprite atlas ≤ 4 MB per template.
- Reduced-effects mode: no shadows/particles, 30 fps cap.

## 5. Drive 3D — technology evaluation (spike before any commitment)

| Option | What it is | Pros | Cons / risks | Verdict (Phase 0) |
|---|---|---|---|---|
| **flutter_scene + Flutter GPU** | Flutter's own 3D renderer on Impeller | Pure Dart, single toolchain | pub.dev docs state "Experimental: do not use in production" (checked 2026-12-11); Impeller/device coverage on low-end Android uncertain | Watch; prototype only |
| **Flame** (2D) / 2.5D | Flutter 2D game engine | Mature, light, same codebase | Not true 3D; parking feel limited | Good for top-down parking drills (MVP of Drive 3D) |
| **Unity as a Library** embedded in Flutter (community plugin) | Native 3D engine view inside the app | Strong physics, tooling, asset pipeline | App size +20–40 MB, two toolchains, plugin maintenance risk, Unity licensing/fees to check | Candidate for full 3D |
| **Godot** (separate app or embed) | Open-source engine | No licence fees | Embedding in Flutter immature | Candidate as a **separate app** |
| **Filament-based Dart packages** (e.g. thermion) | Google Filament renderer bindings | Good PBR rendering | Small community; physics not included | Prototype candidate |
| **WebView + three.js** | Web 3D | Fast to prototype | Performance on low-end devices, offline packaging | Not recommended |

**Decision O-11 (PO, 2026-12-11):** start with lightweight 2.5D exercises using Flame; full 3D remains a separate post-launch module, and no 3D engine is used during the MVP.

Plan: (1) build **Drive 2.5D drills** (parking, dimensions, garage) with Flame from top-down view as a first Drive module; (2) run a 2-week spike comparing Unity-as-a-Library vs a separate Godot app for true 3D (hill start, emergency braking) with metrics: APK size delta, cold start, fps on the reference device, physics accuracy, licence cost; (3) decide with the PO. Drive 3D work starts only after the commercial launch or with a separate team.

Practical-exam scenarios must follow the official practical exam procedure (VM 408/2018 Annex 21, §2) — to be read and recorded in `LEGAL_REFERENCES.md` before design.

## 6. Acceptance criteria (Traffic Lab, Phase 7)
- ≥ 40 reviewed scenarios across 5 kinds at commercial launch (number to be confirmed with content capacity).
- Every scenario has a reviewer, rule references and explanations in 3 languages.
- Performance budget met on the reference device (profile traces).
- Scenario JSON schema validation in CI; renderer golden tests per template.
- Replay and reduced-motion modes work; screen-reader text available for every step.
