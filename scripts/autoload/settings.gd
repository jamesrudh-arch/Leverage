# LEVERAGE: CINDER CITY — Settings (Autoload)
# Accessibility, gameplay, audio, controls settings.
# LOCKED by brief Section 22 — accessibility is a production discipline.
# All settings in scope for the vertical slice (GDD Section 16.1) are here.
extends Node
# Settings is an autoload singleton.

# --- Subtitle settings ---
var subtitle_size: int = 2  # 0=small, 1=medium, 2=large, 3=extra-large
var subtitle_background: int = 1  # 0=off, 1=semi-transparent, 2=solid
var speaker_labels: bool = true
var important_sound_captions: bool = true

# --- Camera settings ---
var camera_sensitivity: float = 0.5  # 0.0 to 1.0
var camera_invert_x: bool = false
var camera_invert_y: bool = false
var reduced_camera_shake: bool = false

# --- Input settings ---
var hold_to_run: bool = false  # false = push-past-threshold to run
var hold_to_dodge: bool = false  # false = tap to dodge
var left_handed_layout: bool = false

# --- Gameplay / difficulty ---
# LOCKED by brief: difficulty does NOT inflate enemy HP.
# These change timing and composition instead.
enum Difficulty { STORY, NORMAL, HARD }
var difficulty: int = Difficulty.NORMAL

# --- Audio ---
var master_volume: float = 1.0
var music_volume: float = 0.7
var sfx_volume: float = 1.0
var vo_volume: float = 1.0

# --- Safe area ---
var safe_area_override: Rect2 = Rect2(0, 0, 0, 0)  # empty = use system safe area

# --- Render scale (PROPOSED per Upgrade Plan — performance scaling) ---
var render_scale: float = 1.0  # 1.0 = native, 0.75 = three-quarter, 0.5 = half

# --- Colorblind mode (release scope, not vertical slice) ---
enum ColorblindMode { NONE, PROTANOPIA, DEUTERANOPIA, TRITANOPIA }
var colorblind_mode: int = ColorblindMode.NONE

func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        SaveSystem.load_settings()

func to_dict() -> Dictionary:
        return {
                "subtitle_size": subtitle_size,
                "subtitle_background": subtitle_background,
                "speaker_labels": speaker_labels,
                "important_sound_captions": important_sound_captions,
                "camera_sensitivity": camera_sensitivity,
                "camera_invert_x": camera_invert_x,
                "camera_invert_y": camera_invert_y,
                "reduced_camera_shake": reduced_camera_shake,
                "hold_to_run": hold_to_run,
                "hold_to_dodge": hold_to_dodge,
                "left_handed_layout": left_handed_layout,
                "difficulty": difficulty,
                "master_volume": master_volume,
                "music_volume": music_volume,
                "sfx_volume": sfx_volume,
                "vo_volume": vo_volume,
                "colorblind_mode": colorblind_mode,
                "render_scale": render_scale,
        }

func from_dict(data: Dictionary) -> void:
        if data.has("subtitle_size"): subtitle_size = int(data["subtitle_size"])
        if data.has("subtitle_background"): subtitle_background = int(data["subtitle_background"])
        if data.has("speaker_labels"): speaker_labels = bool(data["speaker_labels"])
        if data.has("important_sound_captions"): important_sound_captions = bool(data["important_sound_captions"])
        if data.has("camera_sensitivity"): camera_sensitivity = float(data["camera_sensitivity"])
        if data.has("camera_invert_x"): camera_invert_x = bool(data["camera_invert_x"])
        if data.has("camera_invert_y"): camera_invert_y = bool(data["camera_invert_y"])
        if data.has("reduced_camera_shake"): reduced_camera_shake = bool(data["reduced_camera_shake"])
        if data.has("hold_to_run"): hold_to_run = bool(data["hold_to_run"])
        if data.has("hold_to_dodge"): hold_to_dodge = bool(data["hold_to_dodge"])
        if data.has("left_handed_layout"): left_handed_layout = bool(data["left_handed_layout"])
        if data.has("difficulty"): difficulty = int(data["difficulty"])
        if data.has("master_volume"): master_volume = float(data["master_volume"])
        if data.has("music_volume"): music_volume = float(data["music_volume"])
        if data.has("sfx_volume"): sfx_volume = float(data["sfx_volume"])
        if data.has("vo_volume"): vo_volume = float(data["vo_volume"])
        if data.has("colorblind_mode"): colorblind_mode = int(data["colorblind_mode"])
        if data.has("render_scale"): render_scale = float(data["render_scale"])
        _apply_audio_settings()

func _apply_audio_settings() -> void:
        AudioServer.set_bus_volume_db(0, linear_to_db(master_volume))
        # Buses 1, 2, 3 = music, sfx, vo (created in audio_manager.gd)
        if AudioServer.get_bus_count() > 1:
                AudioServer.set_bus_volume_db(1, linear_to_db(music_volume))
        if AudioServer.get_bus_count() > 2:
                AudioServer.set_bus_volume_db(2, linear_to_db(sfx_volume))
        if AudioServer.get_bus_count() > 3:
                AudioServer.set_bus_volume_db(3, linear_to_db(vo_volume))

func get_subtitle_size_pt() -> int:
        match subtitle_size:
                0: return 18
                1: return 22
                2: return 28
                3: return 34
                _: return 28

func get_safe_area(viewport_size: Vector2) -> Rect2:
        if safe_area_override != Rect2(0, 0, 0, 0):
                return safe_area_override
        # On iOS, DisplayServer.get_display_safe_area() returns the notch-aware rect.
        var ds: Rect2i = DisplayServer.get_display_safe_area()
        if ds.size != Vector2i.ZERO:
                return Rect2(ds)
        # Fallback for desktop: 5% margin
        var margin := viewport_size * 0.05
        return Rect2(margin, viewport_size - margin * 2)

func save() -> void:
        SaveSystem.save_settings()
