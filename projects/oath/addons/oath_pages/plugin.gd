@tool
extends EditorPlugin

const MENU := "Oath Pages: Validate and Stage Web"
var report: AcceptDialog
var open_button: Button


func _enter_tree() -> void:
	report = AcceptDialog.new()
	EditorInterface.get_base_control().add_child(report)
	open_button = report.add_button("Open staging folder", true, "open")
	report.custom_action.connect(_open_stage)
	add_tool_menu_item(MENU, _stage)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU)
	report.queue_free()


func _stage() -> void:
	var root := ProjectSettings.globalize_path("res://")
	var script := root.path_join("../../scripts/oath_pages.py").simplify_path()
	var python := "python" if OS.get_name() == "Windows" else "python3"
	var output := []
	var status := OS.execute(python, [script, "--stage", "--project", root], output, true)
	open_button.disabled = status != 0
	report.title = "Oath Pages: staged locally" if status == 0 else "Oath Pages: staging failed"
	report.dialog_text = "\n".join(output).strip_edges()
	if status != 0:
		report.dialog_text += "\nCheck Python 3 and export Web to build/web/index.html first."
	report.popup_centered()


func _open_stage(_action: StringName) -> void:
	OS.shell_show_in_file_manager(ProjectSettings.globalize_path("res://.godot/oath-pages"), true)
