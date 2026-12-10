# Feature matrix

Status values: planned / implemented / compiled / runtime-tested / regression-tested.
"compiled" means the owner's CI built it. Nothing is runtime-tested until the baseline
test has been run and recorded.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Menus | File, Edit, Assets, GameObject, Component, Window, Help | compiled | First build launched the Project Manager; the editor crashed before the fix |
| Menus | GameObject and Component creation (115 entries) | compiled | Table in `editor_node.cpp` |
| Windows | Hierarchy, Project, Console, Import Settings, Events, Tags, Undo History, Animator, Audio Mixer, Profiler, Scene 2D/3D | compiled | Legacy names resolved in `editor_interface.cpp` |
| Layout | Unity-style default layout | implemented | Crash fix not yet confirmed by a launch |
| Shortcuts | Q/W/E/R/T/Y/X/G tool keys | implemented | Syntax-checked only |
| Theme | "Unity Dark" color preset | implemented | Colors are approximations, review in the editor |
| 3D view | Scene view navigation defaults to the Maya scheme (Alt+LMB orbit) | implemented | Closest built-in scheme to Unity; users can switch back in Editor Settings |
| Play mode | Play Mode Tint (`run/play_mode_tint`) | implemented | Tints the editor UI while the project runs; restored on stop |
| Project | New scenes default to `Assets/Scenes`, new scripts to `Assets/Scripts` | implemented | Only when those folders exist |
| Project | `Assets/` folder template for new projects | implemented | Created in `project_dialog.cpp` |
| Build | `optimized_builds.yml` | implemented | Not yet run |
| Addon | `addons/unity_layout` (GDScript, per project) | implemented | Never run in Godot |
| Toggle | Unity Workflow ON/OFF | planned | Phase 1 |
| Registry | Central naming registry | planned | Phase 1 |
| Play mode | Tint, Maximize/Focus/Mute on Play | planned | Mute exists in Game view; the rest is missing |
| Inspector | "Add Component" button at the bottom of the Inspector | implemented | Opens the Add Child Node dialog (search included); a component is a node here |
| Inspector | Component context menu: Reset, Copy Component, Paste Component Values | implemented | Right-click on a category header; Reset restores defaults with undo/redo |
| Inspector | Component menu: Enabled, Move Up, Move Down, Remove Component | implemented | Only on the category of the node's own class, and only when that single node is selected. Enabled toggles `visible` (2D/3D) or `process_mode`. Not a header checkbox yet |
| Inspector | Enable checkbox drawn in the component header | planned | |
| Inspector | Object header: name, Active checkbox, Tag (groups), Layer | planned | |
| Inspector | Lock (pin), Debug mode | planned | |
| Naming | Unity names for node classes in the creation dialog, scene tree and inspector header | planned | Display-only map, class names stay unchanged |
| Prefabs | Prefab Mode, overrides, variants | planned | Godot instanced scenes only |
| C# | .NET-enabled editor build on Windows/macOS | planned | Linux CI only today |
| Physics | Jolt-based Unity-style settings and naming | planned | |
| Physics | PhysX backend | planned | Separate branch and module |
| Rendering | Rendering profiles | planned | |
| Shaders | ShaderLab-style authoring | planned | |
