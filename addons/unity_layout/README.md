# Unity Layout (optional Godot addon)

Gives the Godot editor a Unity-style look: Hierarchy / Project / Console names, GameObject and Component menus, a Unity-like default layout, and an optional Unity theme. It works per project and can be switched off at any time.

## Install
1. Copy the `addons/unity_layout` folder into your project (`res://addons/unity_layout/`).
2. Open Project -> Project Settings -> Plugins and tick **Unity Layout**.
3. The Unity layout is applied. Un-tick the plugin to get the normal Godot layout and theme back.

## Tool menu (Project -> Tools)
- Unity Layout: Apply Unity Layout
- Unity Layout: Restore Godot Layout
- Unity Layout: Use Unity Theme
- Unity Layout: Use Godot Theme (restores your original theme settings)

## Notes and limits
- Per project: other projects keep the normal Godot editor.
- Dock and menu names are renamed at runtime; stock layout keys are kept, so other plugins keep working.
- Editor theme settings are global in Godot (stored in editor settings). The addon remembers your original values and restores them when disabled.
- If you use the custom Unity-layout Godot build, this addon detects it and does nothing.
- Untested: written without a Godot binary available. Please report any errors from the Output panel.
