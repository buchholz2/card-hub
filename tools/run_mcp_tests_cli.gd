extends SceneTree

## CLI: godot --path . --headless --script res://tools/run_mcp_tests_cli.gd
## Descobre suites em res://tests/ e reporta total/passed/failed.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var runner: McpTestRunner = McpTestRunner.new()
	var dir := DirAccess.open("res://tests")
	if dir == null:
		push_error("Cannot open res://tests")
		quit(2)
		return

	var files: PackedStringArray = dir.get_files()
	files.sort()
	var load_errors: PackedStringArray = []
	var suite_count := 0

	for file_name in files:
		if not file_name.ends_with(".gd"):
			continue
		if file_name.begins_with("."):
			continue
		var path := "res://tests/%s" % file_name
		var script: GDScript = load(path) as GDScript
		if script == null:
			load_errors.append("%s (load failed)" % file_name)
			continue
		var instance: Object = script.new()
		if instance == null:
			load_errors.append("%s (new failed)" % file_name)
			continue
		if not (instance is McpTestSuite):
			load_errors.append("%s (not McpTestSuite)" % file_name)
			if instance is RefCounted:
				pass
			elif instance is Object:
				instance.free()
			continue
		var suite: McpTestSuite = instance as McpTestSuite
		suite.suite_setup({})
		runner.run_suite(suite)
		suite.suite_teardown()
		suite._free_tracked()
		suite_count += 1

	var results: Dictionary = runner.get_results(true)
	var total: int = int(results.get("total", 0))
	var passed: int = int(results.get("passed", 0))
	var failed: int = int(results.get("failed", 0))
	var skipped: int = int(results.get("skipped", 0))

	print("=== MCP CLI TEST REPORT ===")
	print("suites=%d total=%d passed=%d failed=%d skipped=%d" % [
		suite_count, total, passed, failed, skipped
	])
	if not load_errors.is_empty():
		print("load_errors=%s" % ", ".join(load_errors))
	for entry in results.get("results", []):
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = entry
		if bool(d.get("passed", false)) and not bool(d.get("skipped", false)):
			continue
		print(
			"[%s] %s/%s — %s"
			% [
				"SKIP" if bool(d.get("skipped", false)) else "FAIL",
				str(d.get("suite", "?")),
				str(d.get("test", "?")),
				str(d.get("message", "")),
			]
		)

	var code := 0 if failed == 0 and load_errors.is_empty() else 1
	quit(code)
