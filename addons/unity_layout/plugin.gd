@tool
extends EditorPlugin
## Unity Layout: an optional, per-project add-on that makes the Godot editor look and feel like Unity.
##
## Everything it changes is undone when the plugin is disabled (Project > Project Settings > Plugins):
##  - dock titles are renamed (Scene -> Hierarchy, FileSystem -> Project, Output -> Console, ...)
##  - the menus "Scene", "Project" and "Editor" are shown as "File", "Assets" and "Window"
##  - new "GameObject" and "Component" menus create nodes (Cube, Camera, Rigidbody, Box Collider, ...)
##  - a "Unity" editor layout is saved and applied (Hierarchy left, Inspector right, Project/Console bottom)
##  - an optional Unity-like editor theme can be turned on/off from Project > Tools
##
## On a Godot build that already has the Unity layout built in, this plugin does nothing.

const NodeTable := preload("res://addons/unity_layout/node_table.gd")

const LAYOUT_NAME := "Unity"
const META_SECTION := "unity_layout"

## Stock dock key -> Unity-style title.
const DOCK_TITLES := {
	"Scene": "Hierarchy",
	"FileSystem": "Project",
	"Output": "Console",
	"Import": "Import Settings",
	"Signals": "Events",
	"Groups": "Tags",
	"History": "Undo History",
	"AnimationTree": "Animator",
	"Audio": "Audio Mixer",
	"Debugger": "Profiler",
	"2D": "Scene 2D",
	"3D": "Scene 3D",
}

## Stock menu title -> Unity-style title.
const MENU_TITLES := {
	"Scene": "File",
	"Project": "Assets",
	"Editor": "Window",
}

## Editor settings changed by "Use Unity Theme". The original values are saved per project and restored by "Use Godot Theme".
const UNITY_THEME := {
	"interface/theme/follow_system_theme": false,
	"interface/theme/color_preset": "Custom",
	"interface/theme/base_color": Color(0.22, 0.22, 0.22),
	"interface/theme/accent_color": Color(0.17, 0.36, 0.53),
	"interface/theme/contrast": 0.15,
	"interface/theme/corner_radius": 2,
}

const TOOL_APPLY_LAYOUT := "Unity Layout: Apply Unity Layout"
const TOOL_RESTORE_LAYOUT := "Unity Layout: Restore Godot Layout"
const TOOL_UNITY_THEME := "Unity Layout: Use Unity Theme"
const TOOL_GODOT_THEME := "Unity Layout: Use Godot Theme"

var _native := false # True on a Godot build that already has the Unity layout built in.
var _renamed_docks: Dictionary = {} # EditorDock -> [old title, old layout key]
var _renamed_menus: Dictionary = {} # PopupMenu -> old menu title
var _menu_bar: MenuBar
var _added_popups: Array[PopupMenu] = []
var _tool_submenu_names: Array[String] = []


func _enter_tree() -> void:
	if EditorInterface.get_dock_by_name("Hierarchy") != null:
		_native = true
		print("Unity Layout: this Godot build already has the Unity layout built in, nothing to do.")
		return

	_rename_docks()
	_add_menus()
	add_tool_menu_item(TOOL_APPLY_LAYOUT, _apply_layout)
	add_tool_menu_item(TOOL_RESTORE_LAYOUT, _restore_godot_layout)
	add_tool_menu_item(TOOL_UNITY_THEME, _use_unity_theme)
	add_tool_menu_item(TOOL_GODOT_THEME, _use_godot_theme)


func _exit_tree() -> void:
	if _native:
		return
	remove_tool_menu_item(TOOL_APPLY_LAYOUT)
	remove_tool_menu_item(TOOL_RESTORE_LAYOUT)
	remove_tool_menu_item(TOOL_UNITY_THEME)
	remove_tool_menu_item(TOOL_GODOT_THEME)
	_remove_menus()
	_restore_docks()


## Called only when the user turns the plugin on in the Plugins tab (not on every editor start).
func _enable_plugin() -> void:
	if _native:
		return
	# Wait one frame so the editor has finished setting the plugin up.
	_apply_layout.call_deferred()


## Called only when the user turns the plugin off in the Plugins tab.
func _disable_plugin() -> void:
	if _native:
		return
	_restore_godot_layout()
	_use_godot_theme()


# ---------------------------------------------------------------- docks

func _rename_docks() -> void:
	for key: String in DOCK_TITLES:
		var dock := EditorInterface.get_dock_by_name(key)
		if dock == null:
			continue
		_renamed_docks[dock] = [dock.title, dock.layout_key]
		# The layout key stays the stock name, so saved layouts keep working with and without this plugin.
		dock.layout_key = key
		dock.title = DOCK_TITLES[key]


func _restore_docks() -> void:
	for dock: EditorDock in _renamed_docks:
		if not is_instance_valid(dock):
			continue
		var old: Array = _renamed_docks[dock]
		dock.title = old[0]
		dock.layout_key = old[1]
	_renamed_docks.clear()


# ---------------------------------------------------------------- menus

func _find_menu_bar(node: Node) -> MenuBar:
	if node is MenuBar:
		return node as MenuBar
	for child in node.get_children():
		var found := _find_menu_bar(child)
		if found != null:
			return found
	return null


func _add_menus() -> void:
	var game_object := _build_node_menu("GameObject")
	var component := _build_node_menu("Component")

	_menu_bar = _find_menu_bar(EditorInterface.get_base_control())
	if _menu_bar == null:
		# Compact or native (global) menu: put the two menus under Project > Tools instead.
		add_tool_submenu_item("GameObject", game_object)
		add_tool_submenu_item("Component", component)
		_tool_submenu_names = ["GameObject", "Component"]
		return

	# Rename the stock menus.
	for i in _menu_bar.get_menu_count():
		var title := _menu_bar.get_menu_title(i)
		if MENU_TITLES.has(title):
			_renamed_menus[_menu_bar.get_menu_popup(i)] = title
			_menu_bar.set_menu_title(i, MENU_TITLES[title])

	# Insert GameObject and Component before "Help".
	var help_popup: PopupMenu = null
	for i in _menu_bar.get_menu_count():
		if _menu_bar.get_menu_title(i) == "Help":
			help_popup = _menu_bar.get_menu_popup(i)
	for popup: PopupMenu in [game_object, component]:
		_menu_bar.add_child(popup)
		_added_popups.append(popup)
		if help_popup != null:
			_menu_bar.move_child(popup, help_popup.get_index())


func _remove_menus() -> void:
	for menu_name in _tool_submenu_names:
		remove_tool_menu_item(menu_name)
	_tool_submenu_names.clear()

	for popup in _added_popups:
		if is_instance_valid(popup):
			if popup.get_parent() != null:
				popup.get_parent().remove_child(popup)
			popup.queue_free()
	_added_popups.clear()

	if is_instance_valid(_menu_bar):
		for popup: PopupMenu in _renamed_menus:
			if not is_instance_valid(popup):
				continue
			for i in _menu_bar.get_menu_count():
				if _menu_bar.get_menu_popup(i) == popup:
					_menu_bar.set_menu_title(i, _renamed_menus[popup])
	_renamed_menus.clear()
	_menu_bar = null


func _build_node_menu(top: String) -> PopupMenu:
	var menu := PopupMenu.new()
	menu.name = top
	menu.id_pressed.connect(_on_create_id)

	# Direct items first.
	for i in NodeTable.ENTRIES.size():
		var entry: Array = NodeTable.ENTRIES[i]
		if entry[0] != top or entry[1] != "" or not ClassDB.class_exists(entry[3]):
			continue
		menu.add_item(entry[2], i)
	if menu.item_count > 0:
		menu.add_separator()

	# Submenus, in the order they first appear in the table.
	var submenus: Dictionary = {}
	for i in NodeTable.ENTRIES.size():
		var entry: Array = NodeTable.ENTRIES[i]
		if entry[0] != top or entry[1] == "" or not ClassDB.class_exists(entry[3]):
			continue
		var sub_name: String = entry[1]
		var submenu: PopupMenu = submenus.get(sub_name)
		if submenu == null:
			submenu = PopupMenu.new()
			submenu.name = sub_name
			submenu.id_pressed.connect(_on_create_id)
			menu.add_submenu_node_item(sub_name, submenu)
			submenus[sub_name] = submenu
		submenu.add_item(entry[2], i)
	return menu


func _on_create_id(id: int) -> void:
	if id < 0 or id >= NodeTable.ENTRIES.size():
		return
	_create_node(NodeTable.ENTRIES[id])


func _create_node(entry: Array) -> void:
	var node := ClassDB.instantiate(entry[3]) as Node
	if node == null:
		push_warning("Unity Layout: cannot create a node of type '%s'." % entry[3])
		return

	var resource_type: String = entry[4]
	if resource_type != "" and ClassDB.class_exists(resource_type) and ClassDB.can_instantiate(resource_type):
		var property: String = entry[5] if entry[5] != "" else "mesh"
		node.set(property, ClassDB.instantiate(resource_type))
	if entry[6] != "":
		node.name = entry[6]

	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		# No scene is open: the new node becomes the scene root.
		EditorInterface.add_root_node(node)
		return

	# Same rule as "Add Child Node": under the first selected node, otherwise under the scene root.
	var parent: Node = root
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if not selected.is_empty():
		parent = selected[0]

	var undo_redo := get_undo_redo()
	undo_redo.create_action("Create " + entry[2])
	undo_redo.add_do_method(parent, "add_child", node, true)
	undo_redo.add_do_method(node, "set_owner", root)
	undo_redo.add_do_reference(node)
	undo_redo.add_undo_method(parent, "remove_child", node)
	undo_redo.commit_action()


# ---------------------------------------------------------------- layout

func _slot_key(slot: int) -> String:
	return "dock_%d" % (slot + 1)


## Saves the "Unity" layout into the editor's layout list (Window/Editor > Layouts) using the stock dock names.
func _write_layout() -> bool:
	var path := EditorInterface.get_editor_paths().get_config_dir().path_join("editor_layouts.cfg")
	var config := ConfigFile.new()
	config.load(path) # A missing file is fine, it is created below.

	var s := LAYOUT_NAME
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_LEFT_UR), "Scene,History")
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_LEFT_UR) + "_selected_tab_idx", 0)
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_RIGHT_UL), "Inspector,Import,Signals,Groups")
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_RIGHT_UL) + "_selected_tab_idx", 0)
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_BOTTOM), "FileSystem,Output")
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_BOTTOM) + "_selected_tab_idx", 0)
	config.set_value(s, _slot_key(EditorDock.DOCK_SLOT_MAIN_SCREEN), "3D,2D,Game,Script,Asset Store")
	config.set_value(s, "dock_hsplit_1", 0)
	config.set_value(s, "dock_hsplit_2", 280)
	config.set_value(s, "dock_hsplit_3", -280)
	config.set_value(s, "dock_hsplit_4", 0)
	for i in range(1, 5):
		config.set_value(s, "dock_split_%d" % i, 0)
	config.set_value(s, "dock_main_split", -270) # Height of the Project / Console window.
	return config.save(path) == OK


func _find_layouts_popup(node: Node) -> PopupMenu:
	if node is PopupMenu:
		var popup := node as PopupMenu
		if _item_index(popup, "Save Layout...") >= 0 and _item_index(popup, "Delete Layout...") >= 0:
			return popup
	for child in node.get_children():
		var found := _find_layouts_popup(child)
		if found != null:
			return found
	return null


## Index of the first item whose text starts with `prefix`, or -1.
func _item_index(popup: PopupMenu, prefix: String) -> int:
	for i in popup.item_count:
		if popup.get_item_text(i).begins_with(prefix):
			return i
	return -1


func _activate_item(popup: PopupMenu, index: int) -> void:
	# Items added without an explicit id are identified by their index.
	var id := popup.get_item_id(index)
	popup.id_pressed.emit(id if id >= 0 else index)


func _apply_layout() -> void:
	if not _write_layout():
		push_warning("Unity Layout: could not save the layout file.")
		return
	var popup := _find_layouts_popup(EditorInterface.get_base_control())
	if popup == null:
		push_warning("Unity Layout: layout saved. Choose '%s' in the editor's Layouts menu to apply it." % LAYOUT_NAME)
		return
	var index := _item_index(popup, LAYOUT_NAME)
	if index < 0:
		# The Layouts menu was built before the layout existed.
		popup.add_item(LAYOUT_NAME)
		popup.set_item_auto_translate_mode(popup.item_count - 1, Node.AUTO_TRANSLATE_MODE_DISABLED)
		index = popup.item_count - 1
	_activate_item(popup, index)


func _restore_godot_layout() -> void:
	var popup := _find_layouts_popup(EditorInterface.get_base_control())
	if popup == null:
		push_warning("Unity Layout: choose 'Default' in the editor's Layouts menu to get the Godot layout back.")
		return
	var index := _item_index(popup, "Default")
	if index >= 0:
		_activate_item(popup, index)


# ---------------------------------------------------------------- theme

func _use_unity_theme() -> void:
	var settings := EditorInterface.get_editor_settings()
	var saved: Variant = settings.get_project_metadata(META_SECTION, "original_theme", {})
	if not (saved is Dictionary) or (saved as Dictionary).is_empty():
		# Remember the current (Godot) theme once, so it can be restored.
		var original := {}
		for key: String in UNITY_THEME:
			original[key] = settings.get_setting(key)
		settings.set_project_metadata(META_SECTION, "original_theme", original)
	for key: String in UNITY_THEME:
		settings.set_setting(key, UNITY_THEME[key])


func _use_godot_theme() -> void:
	var settings := EditorInterface.get_editor_settings()
	var saved: Variant = settings.get_project_metadata(META_SECTION, "original_theme", {})
	if not (saved is Dictionary) or (saved as Dictionary).is_empty():
		return # The Unity theme was never turned on in this project.
	for key: String in saved:
		settings.set_setting(key, saved[key])
	settings.set_project_metadata(META_SECTION, "original_theme", {})
