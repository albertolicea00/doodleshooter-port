@tool
extends EditorPlugin

var export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
	export_plugin = AndroidExportPlugin.new()
	add_export_plugin(export_plugin)

func _exit_tree() -> void:
	remove_export_plugin(export_plugin)
	export_plugin = null

# Only Gradle exports ask for these, and only the "Android Apklis (arm64)" preset uses Gradle,
# so the other Android exports never include the payment library.
class AndroidExportPlugin extends EditorExportPlugin:
	func _get_name() -> String:
		return "ApklisSupport"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["apklis_support/ApklisSupport.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["com.github.z17-cuba:ApklisLicenseValidator:v.1.0.7"])

	func _get_android_dependencies_maven_repos(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["https://jitpack.io"])

	# Permissions the payment library declares and this game does not need.
	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		var contents = ""
		for permission in ["AUTHENTICATE_ACCOUNTS", "CAMERA", "CHANGE_NETWORK_STATE", "REQUEST_IGNORE_BATTERY_OPTIMIZATIONS", "SCHEDULE_EXACT_ALARM", "SYSTEM_ALERT_WINDOW", "USE_CREDENTIALS"]:
			contents += '    <uses-permission android:name="android.permission.%s" tools:node="remove" />\n' % permission
		return contents
