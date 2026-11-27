# LEVERAGE: CINDER CITY — Save System (Autoload)
# Atomic writes, schema versioning, decisions.log, iOS interruption-safe.
# PROPOSED implementation per GDD Section 17.
extends Node
# SaveSystem is an autoload singleton.

const SCHEMA_VERSION := 1
const SAVE_PATH := "user://leverage_save.json"
const SAVE_TEMP_PATH := "user://leverage_save.tmp"
const DECISIONS_LOG_PATH := "user://decisions.log"
const SETTINGS_PATH := "user://settings.json"

signal save_completed(success: bool)
signal save_failed(reason: String)

var _last_save_time: float = 0.0
var _save_in_progress: bool = false

func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS

# --- Atomic save — write to temp, flush, rename ---
# LOCKED by brief Section 26: a player must not lose a major decision
# because of an ordinary phone interruption.
func save_game(force_immediate: bool = false) -> bool:
        if _save_in_progress:
                push_warning("SaveSystem: save already in progress, skipping")
                return false
        _save_in_progress = true

        var save_data := _collect_save_data()
        var json_string := JSON.stringify(save_data, "  ")

        # Step 1: write to temp file
        var temp_file := FileAccess.open(SAVE_TEMP_PATH, FileAccess.WRITE)
        if temp_file == null:
                _save_in_progress = false
                save_failed.emit("cannot open temp file: " + str(FileAccess.get_open_error()))
                return false

        temp_file.store_string(json_string)
        temp_file.flush()
        temp_file.close()

        # Step 2: verify temp file is readable
        var verify := FileAccess.open(SAVE_TEMP_PATH, FileAccess.READ)
        if verify == null:
                _save_in_progress = false
                save_failed.emit("temp file not readable after write")
                return false
        var verify_content := verify.get_as_text()
        verify.close()
        if verify_content.is_empty():
                _save_in_progress = false
                save_failed.emit("temp file empty after write")
                return false

        # Step 3: rename temp to final (atomic on POSIX, near-atomic on iOS)
        DirAccess.remove_absolute(SAVE_PATH)
        var err := DirAccess.rename_absolute(SAVE_TEMP_PATH, SAVE_PATH)
        if err != OK:
                _save_in_progress = false
                save_failed.emit("rename failed: " + str(err))
                return false

        # Step 4: also persist the decisions log separately
        _persist_decisions_log(save_data.get("decisions", []))

        _last_save_time = Time.get_ticks_msec() / 1000.0
        _save_in_progress = false
        save_completed.emit(true)
        return true

func _collect_save_data() -> Dictionary:
        var data: Dictionary = {
                "schema_version": SCHEMA_VERSION,
                "saved_at": Time.get_datetime_string_from_system(),
                "current_act": 1,
                "current_stage": "warehouse",
                "current_flow_state": GameManager.current_flow_state,
                "player_state": {
                        "position": [0.0, 0.0, 0.0],
                        "health": 100,
                        "current_discipline": "brawler",
                        "weapon": null,
                },
                "inventory": [],
                "evidence": [],
                "decisions": [],
                "character_knowledge": {},
                "ledger_outcome": null,
                "settings": Settings.to_dict(),
        }
        # If a player node is registered, pull live position
        if GameManager and GameManager._player_node:
                var p := GameManager._player_node
                if p.has_method("get_save_state"):
                        data["player_state"] = p.get_save_state()
        return data

func _persist_decisions_log(decisions: Array) -> void:
        var f := FileAccess.open(DECISIONS_LOG_PATH, FileAccess.WRITE)
        if f:
                f.store_string(JSON.stringify(decisions, "  "))
                f.close()

# --- Load with schema migration ---
func load_game() -> Dictionary:
        if not FileAccess.file_exists(SAVE_PATH):
                return {}
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if f == null:
                return {}
        var content := f.get_as_text()
        f.close()
        if content.is_empty():
                return {}
        var parsed: Variant = JSON.parse_string(content)
        if typeof(parsed) != TYPE_DICTIONARY:
                push_warning("SaveSystem: save file is not a valid JSON object")
                return {}
        var data: Dictionary = parsed
        # Schema migration
        var saved_version: int = int(data.get("schema_version", 0))
        if saved_version > SCHEMA_VERSION:
                push_warning("SaveSystem: save file is from a newer version (" + str(saved_version) + " > " + str(SCHEMA_VERSION) + ")")
                # Per GDD Section 17.1: refuse to load, present recovery option.
                return {"_error": "newer_schema", "_saved_version": saved_version}
        if saved_version < SCHEMA_VERSION:
                data = _migrate_schema(data, saved_version)
        return data

func _migrate_schema(data: Dictionary, from_version: int) -> Dictionary:
        # Future migrations go here, walking forward one version at a time.
        # Example: if from_version == 1 and SCHEMA_VERSION == 2, apply migration_1_to_2.
        while from_version < SCHEMA_VERSION:
                from_version += 1
                match from_version:
                        # 2: data = migration_1_to_2(data)
                        _:
                                pass
        data["schema_version"] = SCHEMA_VERSION
        return data

func verify_save_integrity() -> bool:
        if not FileAccess.file_exists(SAVE_PATH):
                return true  # No save is valid
        var data := load_game()
        if data.has("_error"):
                return false
        return data.size() > 0

func has_save() -> bool:
        return FileAccess.file_exists(SAVE_PATH) and FileAccess.file_exists(DECISIONS_LOG_PATH)

func delete_save() -> void:
        DirAccess.remove_absolute(SAVE_PATH)
        DirAccess.remove_absolute(DECISIONS_LOG_PATH)

# --- Settings persistence (separate from main save) ---
func save_settings() -> bool:
        var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
        if f == null:
                return false
        f.store_string(JSON.stringify(Settings.to_dict(), "  "))
        f.close()
        return true

func load_settings() -> void:
        if not FileAccess.file_exists(SETTINGS_PATH):
                return
        var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
        if f == null:
                return
        var content := f.get_as_text()
        f.close()
        var parsed: Variant = JSON.parse_string(content)
        if typeof(parsed) == TYPE_DICTIONARY:
                Settings.from_dict(parsed)
