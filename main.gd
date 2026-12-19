extends Node2D
# Snowball Chaos - a squad snowball fight. Everything is drawn in _draw().
# Game logic runs in flat "world" coordinates; proj()/unproj() tilt it onto the
# screen so the lower-left corner is near the player and the upper-right is far.

const W := 320
const H := 224
const HUD_Y := 192.0
const CHARS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,!?-+:'/()%*><"

const S_IDLE := 0
const S_CHARGE := 1
const S_WINDUP := 2
const S_THROW := 3
const S_HIT := 4
const S_REVIVE := 5
const S_DOWN := 6
const S_OUT := 7
const S_CHEER := 8
const S_BURN := 9
const S_SPRAY := 10
const HF_COOL := 15.0
const HF_SPRAY := 2.0
const HF_LINGER := 4.0
# hilt and tip of the sword in each frame of meph.png (from tools/gen_assets.py)
const SWORD := [[32, 42, 38, 26], [26, 40, 33, 25], [36, 39, 41, 23], [19, 26, 4, 17], [43, 34, 62, 36], [20, 27, 23, 14], [32, 42, 38, 26], [35, 22, 35, 3]]
const HF_TURN := 26.0  # how fast the stream can be dragged once it is out, world units a second

const SC_TITLE := 0
const SC_SQUAD := 1
const SC_INTRO := 2
const SC_BATTLE := 3
const SC_RESULT := 4
const SC_FINALE := 5

const LOBBER := 1
const COCOA := 4
const MEPH := 5
const KNIGHT := 6
const PERSON := 7  # 7-10: the four builds of grown-up in the shelter
# what a custom squad may be built from
const PICKS := [0, 1, 2, 3, 4, 6]
const SC_CUT := 6
const CUT_END := 6.6
const SC_SLAY := 7
const SC_TOP := 8
const SC_BARRY := 9
const SC_DDP := 10
const SC_JAZZ := 11
const SC_GARD := 12

const CLS := [
	{"name": "PITCHER", "tag": "ALL-ROUND", "desc": "FAST STRAIGHT THROWS", "hp": 4, "speed": 46.0, "range": 135.0, "cd": 0.85, "charge": 0.65, "dmg": 1, "bspeed": 165.0, "arc": 7.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 24, "py": 6},
	{"name": "LOBBER", "tag": "SPLASH", "desc": "SPLASH OVER WALLS", "hp": 4, "speed": 36.0, "range": 195.0, "cd": 1.9, "charge": 1.0, "dmg": 1, "bspeed": 95.0, "arc": 46.0, "splash": 17.0, "ball": 2, "kb": 4.0, "head": 29, "py": 3},
	{"name": "RUSHER", "tag": "SPEEDY", "desc": "SPEEDY BUT FRAGILE", "hp": 3, "speed": 68.0, "range": 85.0, "cd": 0.4, "charge": 0.35, "dmg": 1, "bspeed": 180.0, "arc": 4.0, "splash": 0.0, "ball": 0, "kb": 2.0, "head": 21, "py": 10},
	{"name": "BRUISER", "tag": "TOUGH", "desc": "TOUGH HEAVY HITTER", "hp": 7, "speed": 30.0, "range": 100.0, "cd": 1.5, "charge": 0.9, "dmg": 2, "bspeed": 120.0, "arc": 9.0, "splash": 0.0, "ball": 1, "kb": 9.0, "head": 27, "py": 4},
	{"name": "COCOA KID", "tag": "THAWS", "desc": "THAWS FRIENDS FAST", "hp": 4, "speed": 50.0, "range": 105.0, "cd": 1.1, "charge": 0.7, "dmg": 1, "bspeed": 150.0, "arc": 7.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 26, "py": 5},
	{"name": "MEPHISTOPHELES", "tag": "DEVIL", "desc": "FLAMING SWORD. UP CLOSE ONLY", "hp": 12, "speed": 36.0, "range": 26.0, "cd": 1.0, "charge": 0.1, "dmg": 99, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 0.0, "head": 41, "py": 15},
	{"name": "SQUIRE", "tag": "SNOWBLADE", "desc": "PACKED-SNOW SWORD. UP CLOSE ONLY", "hp": 4, "speed": 56.0, "range": 19.0, "cd": 0.6, "charge": 0.1, "dmg": 1, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 7.0, "head": 26, "py": 5},
	{"name": "LOCAL", "tag": "", "desc": "", "hp": 2, "speed": 40.0, "range": 13.0, "cd": 1.5, "charge": 0.1, "dmg": 1, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 29, "py": 3},
	{"name": "LOCAL", "tag": "", "desc": "", "hp": 2, "speed": 36.0, "range": 13.0, "cd": 1.5, "charge": 0.1, "dmg": 1, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 29, "py": 3},
	{"name": "LOCAL", "tag": "", "desc": "", "hp": 2, "speed": 44.0, "range": 13.0, "cd": 1.5, "charge": 0.1, "dmg": 1, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 30, "py": 3},
	{"name": "LOCAL", "tag": "", "desc": "", "hp": 3, "speed": 33.0, "range": 13.0, "cd": 1.5, "charge": 0.1, "dmg": 1, "bspeed": 100.0, "arc": 0.0, "splash": 0.0, "ball": 0, "kb": 3.0, "head": 28, "py": 3},
]

const SHELTER := {"name": "THE SHELTER", "bg": 0, "foes": [], "skill": 0.5,
	"obs": [["table", 96, 112], ["table", 168, 92], ["table", 150, 150], ["table", 232, 128]]}
const SH_CHAT := ["NICE SOUP", "COLD OUT", "PASS THE BREAD", "ANY SEATS?", "MORE COFFEE?", "WHAT A STORM", "IS THAT A DEVIL?", "GOOD STEW TODAY", "HA HA HA", "SO THEN I SAID..."]
const SH_DOOR := ["I'M HERE FOR THE FOOD", "IS TIM HERE?", "IS THIS THE SOUP LINE?", "COLD OUT THERE!", "SMELLS GREAT IN HERE", "ROOM FOR ONE MORE?", "WHY IS IT SO QUIET?", "DID I MISS DINNER?"]
const SH_ALARM := ["HE'S GOT A SWORD!", "GET HIM!", "NOT IN HERE!", "GRAB A KNIFE!", "EVERYBODY ON HIM!"]

# Squads list their kids in priority order: a smaller team takes the first N.
const SQUADS := [
	{"name": "ALL-STARS", "kids": [0, 1, 4, 2, 0], "desc": "A BIT OF EVERYTHING. A GOOD FIRST PICK."},
	{"name": "AVALANCHE", "kids": [3, 1, 4, 3, 1], "desc": "SLOW, TOUGH AND LOUD."},
	{"name": "BLIZZARD", "kids": [2, 0, 4, 2, 2], "desc": "FAST AND FRAGILE. SWARM THEM!"},
]

# Obstacle positions are screen points (near-centre of the footprint).
const LEVELS := [
	{"name": "THE BACKYARD", "bg": 0, "foes": [0, 2, 4, 0, 0], "skill": 0.25,
		"obs": [["wallh", 118, 142], ["wallv", 92, 100], ["wallh", 208, 70], ["wallv", 236, 124], ["snowman", 160, 106], ["bush", 168, 168], ["tree", 150, 62]]},
	{"name": "PINE PARK", "bg": 1, "foes": [0, 1, 4, 3, 2], "skill": 0.45,
		"obs": [["tree", 104, 104], ["tree", 146, 158], ["tree", 190, 64], ["tree", 226, 118], ["wallh", 128, 128], ["wallh", 204, 88], ["bush", 160, 106], ["bush", 262, 150]]},
	{"name": "FROZEN POND", "bg": 2, "foes": [1, 3, 4, 0, 1], "skill": 0.6,
		"obs": [["wallv", 100, 132], ["wallv", 222, 86], ["wallh", 132, 66], ["wallh", 200, 158], ["snowman", 64, 96], ["bush", 272, 134]]},
	{"name": "CUL-DE-SAC", "bg": 3, "foes": [3, 1, 4, 2, 0], "skill": 0.72,
		"obs": [["wallh", 102, 122], ["wallv", 128, 172], ["wallh", 222, 92], ["wallv", 204, 52], ["tree", 62, 98], ["tree", 262, 130], ["bush", 164, 110]]},
]

const OBS := {
	"wallh": {"rect": Rect2(-16, -7, 32, 7), "h": 14.0, "split": Vector2i(3, 1)},
	"wallv": {"rect": Rect2(-6, -27, 12, 27), "h": 14.0, "split": Vector2i(1, 3)},
	"tree": {"rect": Rect2(-4, -5, 8, 5), "h": 40.0},
	"snowman": {"rect": Rect2(-6, -5, 12, 5), "h": 20.0},
	"bush": {"rect": Rect2(-9, -6, 18, 6), "h": 7.0},
	"table": {"rect": Rect2(-13, -8, 26, 8), "h": 8.0},
}

const SPAWNS := [Vector2(44, 150), Vector2(76, 170), Vector2(30, 120), Vector2(94, 150), Vector2(62, 126), Vector2(22, 172)]
const HIT_WORDS := ["POW!", "SPLAT!", "OOF!", "BRR!", "WHAP!"]


class Kid:
	var team := 0
	var cls := 0
	var slot := 0
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var hp := 3
	var maxhp := 3
	var st := 0
	var st_t := 0.0
	var face := 1
	var away := false
	var cd := 0.0
	var goal := Vector2.ZERO
	var has_goal := false
	var stuck := 0.0
	var charge := 0.0
	var revives := 1
	var rev_prog := 0.0
	var anim := 0.0
	var moving := false
	var reviving := false
	var flash := 0.0
	var think := 0.0
	var aim := Vector2.ZERO
	var kb := Vector2.ZERO
	var order_t := 0.0
	var since_throw := 0.0
	var step_t := 0.0
	var swing := Vector2.RIGHT
	var slain := false
	var rage := false
	var misses := 0
	var gore: Array = []
	var gone := false
	var pal := -1
	var queue := false
	var slide := Vector2.ZERO
	var bloody := 0
	var bstep := 0.0
	var bfoot := false
	var rage_t := 0.0
	var ash := false
	var spray := 0.0
	var hf_cd := 0.0
	var hf_drop := 0.0


class Pet:
	var kind := 0   # 0 cat, 1 dog
	var pos := Vector2.ZERO
	var goal := Vector2.ZERO
	var st := 0     # 0 frolicking, 1 snowed under, 2 shaking it off, 3 slain
	var st_t := 0.0
	var face := 1
	var anim := 0.0
	var wait := 0.0


class Ball:
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var p := Vector2.ZERO
	var t := 0.0
	var dur := 1.0
	var arc := 0.0
	var z := 0.0
	var team := 0
	var cls := 0


class Part:
	var p := Vector2.ZERO
	var v := Vector2.ZERO
	var z := 0.0
	var vz := 0.0
	var life := 0.0
	var s := 1
	var col := Color.WHITE
	var stain := false
	var ash := false


class Obstacle:
	var pos := Vector2.ZERO
	var wr := Rect2()
	var h := 0.0
	var tex: Texture2D


var xf := Transform2D(Vector2(0.96, -0.28), Vector2(0.30, 0.66), Vector2(0, 62))
var xfi := Transform2D()

var c_dark := Color(0.10, 0.086, 0.17)
var c_white := Color(1, 1, 1)
var c_yellow := Color(1.0, 0.89, 0.35)
var c_red := Color(0.94, 0.30, 0.26)
var c_blue := Color(0.36, 0.60, 1.0)
var c_cyan := Color(0.45, 0.9, 0.88)
var c_green := Color(0.40, 0.90, 0.45)
var c_grey := Color(0.6, 0.64, 0.85)
var c_panel := Color(0.13, 0.13, 0.24)
var c_wall_t := Color(0.97, 0.98, 1.0)
var c_wall_s := Color(0.80, 0.87, 0.98)
var c_wall_w := Color(0.66, 0.76, 0.93)
var c_joint := Color(0.56, 0.67, 0.88)

var tex_kids: Texture2D
var tex_fx: Texture2D
var tex_font: Texture2D
var tex_bg: Array[Texture2D] = []
var tex_obs := {}
var snd := {}
var players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var muted := false

var screen := SC_TITLE
var scr_t := 0.0
var mouse := Vector2.ZERO
var mouse_w := Vector2.ZERO
var paused := false

var squad := 0
var team_n := 3
var instincts := true
var level := 0
var skill := 0.3
var kids: Array[Kid] = []
var balls: Array[Ball] = []
var parts: Array[Part] = []
var obstacles: Array[Obstacle] = []
var wall_pieces: Array = []
var texts: Array = []
var pings: Array = []
var sel: Kid = null
var armed := false
var battle_t := 0.0
var end_t := -1.0
var result := 0
var went := false

# the secret guest
var meph_on := false
var code_n := 0
var code_t := 0.0
var cut_t := 0.0
var cut_return := SC_TITLE
var cut_roared := false
var notice := ""
var notice_t := 0.0
var stains: Array = []
var fires: Array = []
var tex_meph: Texture2D
var shake_t := 0.0
var shake_amp := 0.0
var fin_landed := false
var fin_kills := 0
var fin_roar := false
var fin_stage := 0
var rage_fx_t := 99.0
var slay_kind := 0
var slay_t := 0.0
var slay_step := 0
var slay_word := 0
var hold_t := 0.0
var admin := false
var mercy := false
var mercy_t := 0.0
var glitch_t := 0.0
var glitch_next := 8.0
var custom: Array = [0, 6, 4, 1, 2]
var custom_open := false
var snakes: Array = []
var shelter := false
var sh_hostile := false
var sh_wave := 0
var sh_next := 0.0
var sh_intro_t := 0.0
var top_n := 0
var top_t := -99.0
var top_time := 0.0
var barry_t := 0.0
var jz_n := 0
var jz_key_t := -99.0
var jz_stage := 0
var jz_t := 0.0
var jz_beat := 0.0
var jz_notes: Array = []
var jz_miss := 0
var jz_score := 0
var jz_streak := 0
var jz_best := 0
var jz_fb := ""
var jz_fb_t := 9.0
var jz_d: Array = []
var jz_kills := 0
var jz_won := false
var jz_music: AudioStreamPlayer
var jz_last_pos := -1.0
var jz_rk := 0
var ga_n := 0
var ga_key_t := -99.0
var ga_stage := 0
var ga_t := 0.0
var ga_time := 0.0
var ga_plants: Array = []
var ga_sq: Array = []
var ga_fx: Array = []
var ga_peek: Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var ga_mp := Vector2.ZERO
var ga_face := 1
var ga_goal := -1
var ga_next := 0.0
var ga_first := 0
var ga_won := false
var ga_e := 0.6
var ga_pt := 0.0
var ga_taps := 0
var ga_sw := 0.0
var ga_fe: Array = []
var ga_big := false
var ga_cl: Array = []
var ga_cln := 0
var ga_burns := 0
var ga_cs := -1.0
var ga_csq := 0
const GA_LAST := [
	["MY FAMILY...", "TELL THEM I LOVE THEM!"],
	["I JUST WANTED TO", "UNDERSTAND HUMANS..."],
	["WHY WOULD SHE", "DO THIS TO ME?"],
	["DEAR LORD, SAVE ME..."],
	["IT WAS ONLY", "ONE TOMATO..."],
	["I HAD SO MANY SEEDS", "LEFT TO BURY..."],
	["TELL MY BURROW", "I TRIED."],
	["I THOUGHT WE", "WERE FRIENDS..."],
]
var stats := {}
var run := {}
var stats_on := false
var stat_file := "user://stats.cfg"
const STAT_ROWS := [["rascal", "NEIGHBORHOOD RASCALS"], ["folk", "SHELTER FOLK"], ["snowman", "SNOWMEN"], ["snake", "SNAKES"], ["gary", "BONE COLLECTORS"], ["crowd", "TRACK SPECTATORS"], ["club", "CLUB DANCERS"], ["jazz", "JAZZERCISERS"], ["squinnie", "SQUINNIES"]]
var ddp_n := 0
var ddp_key_t := -99.0
var ddp_stage := 0
var ddp_t := 0.0
var ddp_pos := Vector2.ZERO
var ddp_face := 1
var ddp_walk := 0.0
var ddp_power := 1.0
var ddp_seen := 0.0
var ddp_g := Vector2.ZERO
var ddp_gdir := Vector2.LEFT
var ddp_ggoal := Vector2.ZERO
var ddp_gwait := 0.0
var ddp_gsay := 0.0
var ddp_time := 0.0
var ddp_taps := 0
var ddp_tier := 0
var ddp_hit := false
var ddp_bodies: Array = []
var ddp_trees: Array = []
var ddp_cut := -1.0
var ddp_cut_done := false
var demon_pl: AudioStreamPlayer = null
var adm_n := 0
var adm_t := -99.0
var adm_cine := 0   # 0: normal odds, 1: every slay, 2: never
var adm_nocd := false
var adm_god := false
var hfires: Array = []
var slay_victim: Kid = null
var slay_dir := Vector2.RIGHT
var force_slay := -1
var cparts: Array[Part] = []
var cstains: Array = []
var tex_terror: Texture2D
var tex_awe: Texture2D
var tex_hand: Texture2D
var tex_pets: Texture2D
var pet: Pet = null

# test hooks (command line: -- shot=mode,seconds,path  level=N  squad=N  n=N  sim=N)
var autoplay := false
var sim := false
var shot_mode := ""
var shot_time := 1.0
var shot_path := ""
var demo_mouse := false


func _ready() -> void:
	randomize()
	xfi = xf.affine_inverse()
	tex_kids = load("res://assets/kids.png")
	tex_fx = load("res://assets/fx.png")
	tex_font = load("res://assets/font.png")
	tex_meph = load("res://assets/meph.png")
	tex_terror = load("res://assets/terror.png")
	tex_awe = load("res://assets/awe.png")
	tex_hand = load("res://assets/hand.png")
	tex_pets = load("res://assets/pets.png")
	for i in 4:
		tex_bg.append(load("res://assets/bg%d.png" % i))
	for n: String in ["tree", "snowman", "bush"]:
		tex_obs[n] = load("res://assets/%s.png" % n)
	for n: String in ["throw", "splat", "hit", "down", "revive", "select", "order", "go", "win", "lose", "slash", "meph", "rumble", "gasp", "shing", "laugh", "oh", "my", "god", "fire", "woof", "meow", "arf", "mew", "demon", "cheer", "sss", "dice", "ha", "dou", "ken", "get", "over", "here", "beat", "glitter"]:
		snd[n] = load("res://assets/%s.wav" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	load_stats()
	jz_music = AudioStreamPlayer.new()
	var jst: AudioStreamWAV = load("res://assets/jazz.wav")
	jst.loop_mode = AudioStreamWAV.LOOP_FORWARD
	jst.loop_end = int(jst.get_length() * jst.mix_rate)
	jz_music.stream = jst
	jz_music.volume_db = -12.0
	add_child(jz_music)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/music.wav")
	music.volume_db = -15.0
	add_child(music)
	music.finished.connect(music.play)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var sim_level := -1
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("shot="):
			var sp := a.substr(5).split(",")
			shot_mode = sp[0]
			shot_time = float(sp[1])
			shot_path = sp[2]
		elif a.begins_with("level="):
			level = int(a.substr(6))
		elif a.begins_with("squad="):
			squad = int(a.substr(6))
		elif a.begins_with("slay="):
			force_slay = int(a.substr(5))
		elif a.begins_with("meph="):
			meph_on = true
		elif a.begins_with("n="):
			team_n = int(a.substr(2))
		elif a.begins_with("sim="):
			sim_level = int(a.substr(4))
	if sim_level >= 0:
		run_sim(sim_level)
		return
	music.play()
	if shot_mode != "":
		setup_shot()


func proj(w: Vector2) -> Vector2:
	return xf * w


func rproj(w: Vector2) -> Vector2:
	return (xf * w).round()


func unproj(s: Vector2) -> Vector2:
	return xfi * s


# ------------------------------------------------------------------ test hooks
func run_sim(lv: int) -> void:
	sim = true
	autoplay = true
	for sq in 3:
		var wins := 0
		var total := 0.0
		var stalls := 0
		for n in 6:
			squad = sq
			level = lv
			start_battle()
			screen = SC_BATTLE
			var t := 0.0
			while end_t < 0.0 and t < 300.0:
				battle_update(1.0 / 60.0)
				t += 1.0 / 60.0
			if end_t < 0.0:
				stalls += 1
			if result > 0:
				wins += 1
			total += t
		print("level %d x%d %s: own side won %d/6, avg %.0fs, stalls %d" % [lv, team_n, SQUADS[sq]["name"], wins, total / 6.0, stalls])
	get_tree().quit()


func fake_mouse(button: int, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	Input.parse_input_event(ev)


func fake_key(code: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)


func setup_shot() -> void:
	music.stop()
	muted = true
	match shot_mode:
		"squad":
			screen = SC_SQUAD
			demo_mouse = true
			mouse = Vector2(60, 90)
		"battle":
			autoplay = true
			start_battle()
			screen = SC_BATTLE
		"aim", "pause", "intro", "hover":
			start_battle()
			demo_mouse = true
			mouse = Vector2(214, 84)
			if shot_mode != "intro":
				screen = SC_BATTLE
			if shot_mode == "hover":
				mouse = proj(kids[team_n].pos) + Vector2(0, -10)
			paused = shot_mode == "pause"
		"code":
			start_battle()
			screen = SC_BATTLE
			shot_mode = ""
			await get_tree().create_timer(0.3).timeout
			var n0 := kids.size()
			var e1 := InputEventKey.new()
			e1.keycode = KEY_6
			e1.pressed = true
			e1.ctrl_pressed = true
			Input.parse_input_event(e1)
			await get_tree().create_timer(0.2).timeout
			fake_key(KEY_6)
			await get_tree().create_timer(0.2).timeout
			print("after two presses, cutscene started: ", screen == SC_CUT)
			fake_key(KEY_6)
			await get_tree().create_timer(0.3).timeout
			print("after Ctrl+6,6,6 cutscene playing: ", screen == SC_CUT)
			await get_tree().create_timer(CUT_END + 0.3).timeout
			print("after cutscene: back in battle=", screen == SC_BATTLE, " unlocked=", meph_on, " squad grew by ", kids.size() - n0)
			print("he is the selected character straight away: ", sel != null and sel.cls == MEPH)
			fake_key(KEY_1 + team_n)
			await get_tree().create_timer(0.2).timeout
			print("his number key (", team_n + 1, ") selects him: ", sel.cls == MEPH)
			var foe := nearest_foe(sel)
			foe.think = 99.0
			foe.has_goal = false
			sel.pos = foe.pos + Vector2(-14, 4)
			sel.has_goal = false
			sel.cd = 0.0
			demo_mouse = true
			mouse = proj(foe.pos)
			await get_tree().create_timer(0.1).timeout
			fake_mouse(MOUSE_BUTTON_LEFT, true)
			await get_tree().create_timer(0.08).timeout
			fake_mouse(MOUSE_BUTTON_LEFT, false)
			await get_tree().create_timer(0.5).timeout
			print("  (distance at click ", snappedf(sel.pos.distance_to(foe.pos), 1.0), ", his state ", sel.st, ", hp ", sel.hp, ")")
			print("sword click: target out for good=", foe.st == S_OUT and foe.revives == 0, " skull flag=", foe.slain, " stains=", stains.size(), " fire prints=", fires.size())
			get_tree().quit()
			return
		"cut":
			start_battle()
			screen = SC_BATTLE
			muted = false
			enter_code()
			muted = true
		"finale":
			start_finale()
		"glitch":
			screen = SC_TITLE
			meph_on = true
			glitch_t = 30.0
			sfx("demon")
			if DisplayServer.get_name() == "headless":
				shot_mode = ""
				await get_tree().create_timer(0.3).timeout
				print("slipping: music pitch=", snappedf(music.pitch_scale, 0.01))
				glitch_t = 0.0
				await get_tree().create_timer(0.2).timeout
				print("after: music pitch=", snappedf(music.pitch_scale, 0.01))
				var hits := 0
				glitch_next = 0.0
				for i in 400:
					glitch_next = 0.0
					glitch_t = 0.0
					await get_tree().process_frame
					if glitch_t > 0.0:
						hits += 1
				print("400 checks: glitched ", hits, " times (expect about 160)")
				var short := 0
				var long := 0
				for i in 300:
					glitch_next = 0.0
					glitch_t = 0.0
					await get_tree().process_frame
					if glitch_t > 0.4:
						long += 1
					elif glitch_t > 0.0:
						short += 1
				print("of those that fired: cut short=", short, " full length=", long)
				get_tree().quit()
				return
		"admin":
			start_battle()
			screen = SC_BATTLE
			fake_key(KEY_QUOTELEFT)
			fake_key(KEY_6)
			fake_key(KEY_6)
			await get_tree().create_timer(0.1).timeout
			var two := admin
			fake_key(KEY_6)
			await get_tree().create_timer(0.1).timeout
			if DisplayServer.get_name() == "headless":
				shot_mode = ""
				print("after tilde 6 6: open=", two, "   after third 6: open=", admin, "   Ctrl code untouched: meph=", meph_on)
				var bt0 := battle_t
				await get_tree().create_timer(0.3).timeout
				print("battle frozen while open: ", battle_t == bt0)
				for id: String in ["slay0", "slay1", "slay2", "slay3", "slay4", "slay5", "slay6", "slay7"]:
					admin = true
					adm_do(id)
					print(id, ": cinematic playing=", screen == SC_SLAY, " kind=", slay_kind, " panel closed=", not admin)
					await get_tree().create_timer(9.2 if id == "slay5" else (8.0 if id == "slay4" else 6.0)).timeout
					print("   back in battle=", screen == SC_BATTLE)
					if id == "slay5":
						var sp0: Vector2 = snakes[0]["p"] if snakes.size() > 0 else Vector2.ZERO
						await get_tree().create_timer(3.0).timeout
						print("   snake eyes: snakes on the map=", snakes.size(), "  first one has slithered ", snappedf(sp0.distance_to(snakes[0]["p"]), 0.1), " units")
						var mm0 := adm_meph()
						mm0.pos = (snakes[0]["p"] as Vector2) - Vector2(12, 0)
						mm0.aim = snakes[0]["p"]
						mm0.misses = 0
						meph_slash(mm0)
						print("   sword on a snake: dead=", snakes[0]["dead"], "  counted as a hit=", mm0.misses == 0, "  the other still alive=", not snakes[1]["dead"])
					if id == "slay4" or id == "slay6":
						var ashp := 0
						for q in parts:
							if q.ash:
								ashp += 1
						var blood0 := 0
						for stn: Array in stains:
							if stn.size() < 5:
								blood0 += 1
						await get_tree().create_timer(5.0).timeout
						var ashs := 0
						for stn: Array in stains:
							if stn.size() > 4:
								ashs += 1
						print("   ", id, ": ash in the air on return=", ashp, "  ash stains 5s later=", ashs, "  blood stains=", blood0, "  body hidden=", slay_victim.gone)
				adm_do("snow")
				for k in kids:
					if k.team == 0 and k.cls != MEPH:
						sel = k
				await get_tree().create_timer(0.4).timeout
				print("one snowman left: battle still going=", end_t < 0.0, " none-may-live message=", mercy)
				print("   banner clock running=", mercy_t > 0.0 and mercy_t < 1.0, " (shown while under 6s, fading from 5s)")
				var saw := false
				for i in 80:
					await get_tree().create_timer(0.1).timeout
					if screen == SC_SLAY:
						saw = true
						break
				print("   he walks over and cuts it on his own: cinematic=", saw, " kind=", slay_kind)
				await get_tree().create_timer(8.0).timeout
				print("   then victory: ", result == 1 and (screen == SC_RESULT or end_t >= 0.0))
				adm_do("rage")
				print("rage: enraged=", adm_meph().rage)
				adm_do("cut")
				print("summoning: cutscene playing=", screen == SC_CUT)
				await get_tree().create_timer(CUT_END + 0.3).timeout
				print("   back in battle=", screen == SC_BATTLE, " meph=", meph_on)
				adm_do("win")
				await get_tree().create_timer(3.0).timeout
				print("win: result screen=", screen == SC_RESULT, " result=", result)
				adm_do("lose")
				await get_tree().create_timer(3.0).timeout
				print("lose: result screen=", screen == SC_RESULT, " result=", result)
				adm_do("lv3")
				print("battle 4: level=", level + 1, " intro or battle=", screen == SC_INTRO or screen == SC_BATTLE)
				adm_do("fin1")
				print("meph ending: finale=", screen == SC_FINALE, " meph=", meph_on)
				adm_do("fin0")
				print("normal ending: finale=", screen == SC_FINALE, " meph=", meph_on)
				adm_do("meph"); adm_do("cine"); adm_do("nocd"); adm_do("god"); adm_do("size")
				print("switches: meph=", meph_on, " cine=", adm_cine, " no cooldown=", adm_nocd, " unhurtable=", adm_god, " kids per side=", team_n)
				admin = true
				fake_key(KEY_ESCAPE)
				await get_tree().create_timer(0.1).timeout
				print("esc closes: ", not admin)
				get_tree().quit()
				return
		"hellfire":
			# spray at a foe some way off; in windowed runs this is also the screenshot
			start_battle()
			screen = SC_BATTLE
			var hm: Kid = null
			for k in kids:
				if k.cls == MEPH:
					hm = k
			sel = hm
			var hfoe := nearest_foe(hm)
			for k in kids:
				k.think = 99.0
				k.has_goal = false
				k.cd = 99.0
			hm.pos = hfoe.pos + Vector2(-70, 20)
			demo_mouse = true
			mouse = proj(hfoe.pos)
			mouse_w = hfoe.pos
			start_spray(hm)
			get_tree().create_timer(0.9).timeout.connect(func() -> void: mouse = proj(hfoe.pos) + Vector2(-40, 34))
			get_tree().create_timer(1.5).timeout.connect(func() -> void: mouse = proj(hfoe.pos) + Vector2(-90, 20))
			if DisplayServer.get_name() == "headless":
				shot_mode = ""
				await get_tree().create_timer(0.5).timeout
				print("0.5s: spraying=", hm.st == S_SPRAY, " foe burning=", hfoe.st == S_BURN, " ground fires=", hfires.size())
				await get_tree().create_timer(2.0).timeout
				print("2.5s: landing point moved ", snappedf(hfires[hfires.size() - 1]["p"].distance_to(hfoe.pos), 1.0), " units toward a cursor ", snappedf(unproj(mouse).distance_to(hfoe.pos), 1.0), " away")
				print("2.5s: spray over=", hm.st != S_SPRAY, " foe is ash=", hfoe.st == S_OUT and hfoe.ash, " skull=", hfoe.slain, " cooldown left=", snappedf(hm.hf_cd, 0.1), " ground fires=", hfires.size())
				var other: Kid = nearest_foe(hm)
				other.pos = hfires[hfires.size() - 1]["p"]
				await get_tree().create_timer(0.3).timeout
				print("foe standing in burning ground ignites=", other.st == S_BURN)
				await get_tree().create_timer(4.2).timeout
				print("7s: ground fires left=", hfires.size(), " cooldown left=", snappedf(hm.hf_cd, 0.1))
				get_tree().quit()
				return
		"pet":
			start_battle()
			screen = SC_BATTLE
			for k in kids:
				k.think = 99.0
				k.has_goal = false
				k.cd = 99.0
			for kind in 2:
				spawn_pet(kind)
				var nm := "dog" if kind == 1 else "cat"
				var p0 := pet.pos
				await get_tree().create_timer(2.5).timeout
				print(nm, ": wandered ", snappedf(pet.pos.distance_to(p0), 1.0), " units in 2.5s, inside a barrier=", in_wall(pet.pos))
				var tb := Ball.new()
				tb.a = pet.pos
				tb.b = pet.pos
				tb.p = pet.pos
				tb.dur = 0.5
				tb.t = 0.6
				balls.append(tb)
				await get_tree().create_timer(0.2).timeout
				print("   snowball: snowed under=", pet.st == 1, " ball used up=", not balls.has(tb))
				await get_tree().create_timer(1.3).timeout
				print("   then shaking=", pet.st == 2)
				await get_tree().create_timer(1.0).timeout
				print("   then frolicking again=", pet.st == 0)
				var pm: Kid = adm_meph()
				pm.pos = pet.pos + Vector2(-14, 2)
				pet.goal = pet.pos
				pet.wait = 9.0
				pm.cd = 0.0
				pm.aim = pet.pos
				pm.st = S_WINDUP
				pm.st_t = 0.0
				await get_tree().create_timer(0.5).timeout
				print("   sword: slain=", pet.st == 3, " counted as a hit (misses=", pm.misses, ")")
			# a frozen teammate and a frozen enemy, both in the arc
			var pm2: Kid = adm_meph()
			var mate: Kid = null
			for k in kids:
				if k.team == 0 and k != pm2 and up(k) and mate == null:
					mate = k
			var foe2 := nearest_foe(pm2)
			var stand: Kid = null
			for k in kids:
				if k.team == 0 and k != pm2 and k != mate and up(k):
					stand = k
			mate.st = S_DOWN
			mate.hp = 0
			foe2.st = S_DOWN
			foe2.hp = 0
			mate.pos = pm2.pos + Vector2(14, -5)
			foe2.pos = pm2.pos + Vector2(14, 5)
			if stand != null:
				stand.pos = pm2.pos + Vector2(16, 0)
			adm_cine = 2
			pm2.cd = 0.0
			pm2.aim = pm2.pos + Vector2(20, 0)
			pm2.st = S_WINDUP
			pm2.st_t = 0.0
			await get_tree().create_timer(0.5).timeout
			print("frozen enemy slain=", foe2.st == S_OUT and foe2.slain, "  frozen teammate slain=", mate.st == S_OUT and mate.slain, "  standing teammate unharmed=", stand != null and up(stand) and stand.hp == stand.maxhp)
			if DisplayServer.get_name() == "headless":
				get_tree().quit()
				return
		"mercy":
			# screenshots of the banner: the time asked for is how long it has been up
			start_battle()
			screen = SC_BATTLE
			adm_do("snow")
			for k in kids:
				k.think = 99.0
				k.has_goal = false
				k.cd = 99.0
			instincts = false
			sel = kids[0]
		"custom":
			# the loadout builder, driven by clicks
			screen = SC_SQUAD
			if DisplayServer.get_name() == "headless":
				team_n = 4
				mouse = custom_btn().get_center()
				press_left()
				print("builder opens from the squad screen: ", custom_open)
				var before := custom.duplicate()
				mouse = slot_box(0).position + Vector2(45, 50)
				press_left()
				mouse = slot_box(2).position + Vector2(10, 50)
				press_left()
				print("slot 1 next: ", CLS[before[0]]["name"], " -> ", CLS[custom[0]]["name"], "   slot 3 previous: ", CLS[before[2]]["name"], " -> ", CLS[custom[2]]["name"])
				for n in 6:
					mouse = slot_box(3).position + Vector2(45, 50)
					press_left()
				print("six clicks go all the way round: ", custom[3] == before[3])
				custom = [6, 6, 3, 0, 1]
				mouse = go_box().get_center()
				press_left()
				var got := []
				for k in kids:
					if k.team == 0:
						got.append(CLS[k.cls]["name"])
				print("fight started=", screen != SC_SQUAD, " squad=", got)
				# the Squire: a swing at a foe in reach, and one out of reach
				screen = SC_BATTLE
				var sq: Kid = kids[0]
				var foe: Kid = null
				for k in kids:
					k.think = 99.0
					k.cd = 99.0
					if k.team == 1 and foe == null:
						foe = k
				instincts = false
				foe.pos = sq.pos + Vector2(14, 0)
				var hp0 := foe.hp
				sq.cd = 0.0
				sel = sq
				mouse_w = foe.pos
				armed = true
				release_left()
				for i in 30:
					await get_tree().process_frame
				print("Squire swing in reach: foe hp ", hp0, " -> ", foe.hp, "   no snowball thrown=", balls.size() == 0, "   squire hp=", sq.maxhp, "   snow in the air=", parts.size())
				foe.pos = sq.pos + Vector2(40, 0)
				foe.st = S_IDLE
				var hp1 := foe.hp
				sq.cd = 0.0
				sq.st = S_IDLE
				armed = true
				release_left()
				for i in 30:
					await get_tree().process_frame
				print("Squire swing out of reach: foe hp ", hp1, " -> ", foe.hp)
				get_tree().quit()
				return
			custom_open = true
			demo_mouse = true
			mouse = slot_box(1).position + Vector2(45, 50)
		"shelter":
			if DisplayServer.get_name() == "headless":
				screen = SC_FINALE
				scr_t = fin_turn() + 6.0
				var e := InputEventKey.new()
				e.keycode = KEY_T
				e.ctrl_pressed = true
				e.pressed = true
				_unhandled_input(e)
				fake_key(KEY_O)
				fake_key(KEY_P)
				await get_tree().process_frame
				await get_tree().process_frame
				print("Ctrl+T, O, P after the throne ending starts the intro: ", screen == SC_TOP)
				await get_tree().create_timer(7.0).timeout
				var ppl := 0
				for k in kids:
					if is_person(k):
						ppl += 1
				print("after the intro: in the shelter=", shelter and screen == SC_BATTLE, " people=", ppl, " hostile=", sh_hostile)
				await get_tree().create_timer(4.0).timeout
				print("left alone for 4s: still calm=", not sh_hostile, " squad unharmed=", kids[0].hp == kids[0].maxhp)
				autoplay = true
				Engine.time_scale = 3.0
				var t0 := battle_t
				var arrived := false
				while end_t < 0.0 and battle_t - t0 < 240.0:
					await get_tree().process_frame
					if sh_wave < 36 and not arrived:
						arrived = true
						print("   first swing made them hostile=", sh_hostile, "; a newcomer has walked in, ", sh_wave, " more to come")
				var dead := 0
				var total := 0
				for k in kids:
					if is_person(k):
						total += 1
						if not up(k):
							dead += 1
				var mh := adm_meph()
				scr_t = 1.0
				screen = SC_RESULT
				press_left()
				print("click after winning the shelter goes to the shrine scene: ", screen == SC_BARRY)
				print("run tally: ", run)
				print("ended=", end_t >= 0.0, " result=", result, " after ", snappedf(battle_t - t0, 1.0), "s: people down ", dead, "/", total, " arrivals left=", sh_wave, " meph hp=", mh.hp if mh != null else 0)
				Engine.time_scale = 1.0
				get_tree().quit()
				return
			if shot_path.contains("barry"):
				start_barry()
				barry_t = shot_time
				shot_time = 0.2
			elif shot_path.contains("top"):
				start_top()
				top_time = shot_time
				shot_time = 0.2
			else:
				start_shelter()
				if shot_path.contains("fight"):
					sh_intro_t = 0.0
					autoplay = true
		"ddp":
			if DisplayServer.get_name() == "headless":
				screen = SC_FINALE
				meph_on = true
				scr_t = fin_turn() + 6.0
				var e2 := InputEventKey.new()
				e2.keycode = KEY_D
				e2.ctrl_pressed = true
				e2.pressed = true
				_unhandled_input(e2)
				fake_key(KEY_D)
				fake_key(KEY_P)
				await get_tree().process_frame
				await get_tree().process_frame
				print("Ctrl+D, D, P after the throne ending starts it: ", screen == SC_DDP and ddp_stage == 0)
				ddp_t = 9.0
				await get_tree().process_frame
				await get_tree().process_frame
				print("after the intro: rules card=", ddp_stage == 1)
				ddp_t = 1.0
				ddp_click()
				print("hiding started=", ddp_stage == 2)
				# out of sight behind a tree: not seen
				ddp_time = 20.0
				ddp_g = Vector2(200, 100)
				ddp_gdir = Vector2.LEFT
				ddp_trees = [Vector2(150, 103)]
				ddp_pos = Vector2(120, 100)
				print("tree between them: seen=", ddp_sees())
				ddp_pos = Vector2(120, 140)
				print("in the open in front of her: seen=", ddp_sees())
				ddp_pos = Vector2(260, 100)
				print("behind her back: seen=", ddp_sees())
				ddp_set(1)
				ddp_set(2)
				autoplay = true
				Engine.time_scale = 3.0
				while ddp_stage == 2 and ddp_time < 200.0:
					await get_tree().process_frame
				print("running straight away from her, found after ", snappedf(ddp_time, 0.1), "s, power x", snappedf(ddp_power, 0.1))
				while ddp_stage != 5:
					await get_tree().process_frame
				print("rating shown, she is dealt with, on to the track: ", ddp_stage == 5, " collectors on the tally=", stats.get("gary", 0))
				autoplay = false
				for tp: Array in [[20, 1.0], [35, 2.0], [45, 3.0], [50, 5.0]]:
					ddp_set(5)
					ddp_t = 1.5
					for i in int(tp[0]):
						ddp_key(KEY_SPACE)
					ddp_power = tp[1]
					ddp_t = 6.1
					while ddp_stage != 7:
						await get_tree().process_frame
					print("   ", tp[0], " taps x power ", tp[1], ": tier=", ddp_tier, " landed on the crowd=", ddp_hit, " flying bodies=", ddp_bodies.size(), " stains=", cstains.size())
				ddp_t = 2.0
				ddp_click()
				print("click on the result returns to the title: ", screen == SC_TITLE, "; spectators on the tally=", stats.get("crowd", 0))
				Engine.time_scale = 1.0
				get_tree().quit()
				return
			var parts2 := shot_path.get_file().get_basename().split("_")
			var is_sum := parts2.size() >= 3 and parts2[1] == "sum"
			if is_sum:
				# the end-of-run card
				meph_on = parts2[2] == "m"
				level = 2
				start_battle()
				run = {"won": 2, "rascal": 9, "m_ball": 7, "m_ssword": 2}
				if meph_on:
					run = {"won": 4, "rascal": 11, "snowman": 6, "snake": 2, "m_ball": 3, "m_sword": 14, "m_fire": 2, "fin": 4}
					level = 3
				result = 1 if meph_on else -1
				end_t = 0.0
				screen = SC_RESULT
				scr_t = 2.0
			else:
				start_ddp(0)
			if not is_sum and parts2.size() >= 3:
				var stg := int(parts2[1])
				if stg >= 1:
					ddp_set(1)
				if stg >= 2:
					ddp_set(stg)
				if stg == 2:
					ddp_time = 12.0
					ddp_pos = Vector2(100, 150)
					ddp_g = Vector2(210, 150)
					ddp_ggoal = ddp_g
					ddp_gwait = 9.0
					ddp_gdir = Vector2.LEFT
				if stg == 3 or stg == 4:
					ddp_power = 3.4
					ddp_time = 24.0
				if stg == 5:
					ddp_taps = 23
					ddp_power = 3.4
				if stg == 6:
					ddp_taps = 50
					ddp_power = float(parts2[2])
					ddp_set(6)
					if shot_path.contains("belt"):
						ddp_cut_done = true
						ddp_cut = shot_time
						shot_time = 0.0
					else:
						ddp_cut_done = true
				if stg == 7:
					ddp_taps = 44
					ddp_power = 3.4
					ddp_tier = 2
					ddp_hit = true
				ddp_t = shot_time
				shot_time = 0.25
		"gard":
			if DisplayServer.get_name() == "headless":
				screen = SC_FINALE
				meph_on = true
				scr_t = fin_turn() + 6.0
				var e4 := InputEventKey.new()
				e4.keycode = KEY_A
				e4.ctrl_pressed = true
				e4.pressed = true
				_unhandled_input(e4)
				fake_key(KEY_P)
				await get_tree().process_frame
				await get_tree().process_frame
				print("Ctrl+A, P after the throne ending starts the garden: ", screen == SC_GARD and ga_stage == 0)
				Engine.time_scale = 4.0
				while ga_stage == 0:
					await get_tree().process_frame
				ga_t = 1.0
				ga_click()
				print("intro ran through to the rules, click starts the watering: ", ga_stage == 2)
				while ga_stage == 2:
					await get_tree().process_frame
				print("nobody waters anything: garden lost=", ga_stage == 3, " after ", int(ga_time), "s")
				ga_set(2)
				ga_time = 12.0
				ga_next = 0.0
				await get_tree().process_frame
				await get_tree().process_frame
				print("first squinnie out: slow motion with a target=", ga_first == 1, " squinnies=", ga_sq.size())
				mouse = (ga_sq[0]["p"] as Vector2) + Vector2(2, -4)
				var s0 := int(stats.get("squinnie", 0))
				ga_click()
				for bi in 4:
					ga_sq.append({"p": Vector2(100, 100), "to": 0, "eat": false})
					ga_burn(0)
				print("the fifth one burned starts its cut scene: ", ga_cs >= 0.0 and ga_burns == 5)
				await get_tree().create_timer(6.0).timeout
				print("cut scene over, garden running again: ", ga_cs < 0.0 and ga_stage == 2)
				print("clicking it: immolated=", ga_sq.size() == 0, " counted=", int(stats.get("squinnie", 0)) == s0 + 5, " back to full speed=", ga_first == 2)
				mouse = (ga_plants[4]["p"] as Vector2) + Vector2(0, -10)
				ga_plants[4]["w"] = 0.1
				ga_click()
				await get_tree().create_timer(4.0).timeout
				print("clicking a dry plant: he walked over and watered it=", float(ga_plants[4]["w"]) > 0.6)
				for run_i in 2:
					ga_set(2)
					autoplay = true
					while ga_stage == 2:
						await get_tree().process_frame
					print("test gardener run: all six grown=", ga_stage == 4, " in ", int(ga_time), "s, worst wither=", snappedf(ga_plants.map(func(pl: Dictionary) -> float: return float(pl["wi"])).max(), 0.01))
				ga_set(4)
				while ga_stage != 6:
					await get_tree().process_frame
				print("bloom, then the bedroom, then the pillow fight: ", ga_stage == 6)
				while ga_stage == 6:
					await get_tree().process_frame
				print("slow tapper: lasted ", snappedf(ga_pt, 0.1), "s score=", ga_score(), " big finish=", ga_big)
				ga_set(6)
				autoplay = false
				ga_keydown(KEY_SPACE)
				ga_pt = 35.0
				ga_e = 0.01
				while ga_stage == 6:
					await get_tree().process_frame
				print("lasting 35s: big finish=", ga_big, " laundry thrown=", ga_cl.size())
				while ga_stage != 8:
					await get_tree().process_frame
				ga_t = 2.0
				ga_click()
				print("score card, click returns to the title: ", screen == SC_TITLE)
				Engine.time_scale = 1.0
				get_tree().quit()
				return
			var gp := shot_path.get_file().get_basename().split("_")
			var gst := int(gp[1])
			start_gard(2 if gst == 3 or gst == 4 else (gst if gst < 7 else 6))
			if gst == 3 or gst == 4:
				ga_set(gst)
			var gv := float(gp[2])
			if gst == 0 or gst == 5:
				ga_t = gv
			elif gst == 2:
				ga_time = gv
				for i in 6:
					ga_plants[i]["g"] = clampf(gv / 50.0 + i * 0.07, 0.0, 1.0)
					ga_plants[i]["w"] = fposmod(i * 0.37 + 0.2, 1.0)
				ga_plants[2]["w"] = 0.0
				ga_plants[2]["wi"] = 0.7
				ga_peek = [1.0, 0.0, 1.0, 0.0, 0.0, 1.0]
				if shot_path.contains("cut"):
					ga_cs = gv
					ga_csq = int(gv * 3.0) % GA_LAST.size()
				ga_goal = 1
				ga_mp = Vector2(140, 130)
				if gv >= 12.0:
					ga_sq.append({"p": Vector2(252, 150), "to": 5, "eat": false})
					ga_sq.append({"p": Vector2(94, 181), "to": 3, "eat": true})
					ga_fx.append({"p": Vector2(200, 100), "t": 0.3})
					ga_first = 1 if gv < 13.0 else 2
			elif gst == 3:
				for i in 6:
					ga_plants[i]["wi"] = 0.9
					ga_plants[i]["w"] = 0.0
				ga_t = 2.0
			elif gst == 4:
				for i in 6:
					ga_plants[i]["g"] = 1.0
			elif gst == 6:
				ga_taps = 40
				ga_pt = gv
				ga_sw = 3.0
				for i in 6:
					ga_cl.append({"p": Vector2(40 + i * 46, 70 + (i % 3) * 40), "v": Vector2(1, 1) if i < 2 else Vector2.ZERO, "r": i * 0.8, "w": 0.0, "k": i % 4, "gy": 300.0, "t": 0.2 if i < 2 else 5.0})
				ga_cln = 99
			elif gst >= 7:
				ga_taps = 150
				ga_pt = gv
				ga_set(7)
				if gst == 8:
					ga_stage = 8
				ga_t = 1.3 if gst == 7 else 1.0
			shot_time = 0.3
		"jazz":
			if DisplayServer.get_name() == "headless":
				screen = SC_FINALE
				meph_on = true
				scr_t = fin_turn() + 6.0
				var e3 := InputEventKey.new()
				e3.keycode = KEY_H
				e3.ctrl_pressed = true
				e3.pressed = true
				_unhandled_input(e3)
				fake_key(KEY_P)
				await get_tree().process_frame
				await get_tree().process_frame
				print("Ctrl+H, P after the throne ending starts the club: ", screen == SC_JAZZ and jz_stage == 0)
				Engine.time_scale = 4.0
				while jz_stage == 0:
					await get_tree().process_frame
				print("club scene ran through: dancers down=", jz_kills, "/14, on the tally=", stats.get("club", 0) > 0, ", rules card=", jz_stage == 1)
				jz_t = 1.0
				jz_click()
				autoplay = true
				while jz_stage == 2 and jz_beat < 120.0:
					await get_tree().process_frame
				print("played on the beat to beat 120: misses=", jz_miss, " streak=", jz_streak, " score=", jz_score, " tempo=", int(120.0 * jz_pitch()), " level=", JZ_LV[jz_lv()])
				autoplay = false
				jz_press()
				jz_beat = 120.5
				var m0 := jz_miss
				jz_notes = jz_notes.filter(func(n: Array) -> bool: return float(n[0]) > 124.0)
				jz_press()
				print("a press with no note near counts as a miss: ", jz_miss == m0 + 1)
				while jz_stage == 2:
					await get_tree().process_frame
				print("left alone after that: failed=", not jz_won, " misses=", jz_miss, " at beat ", int(jz_beat), ", rampage scene started=", jz_stage == 4)
				var j0 := int(stats.get("jazz", 0))
				while jz_stage == 4:
					await get_tree().process_frame
				print("studio, head office and park ran through: score card=", jz_stage == 3, " jazzercisers added to the tally=", int(stats.get("jazz", 0)) - j0)
				jz_set(2)
				autoplay = true
				while jz_stage == 2:
					await get_tree().process_frame
				print("played perfectly to the end: completed=", jz_won, " misses=", jz_miss, " top tempo=", int(120.0 * jz_pitch()), " level=", JZ_LV[jz_lv()])
				jz_t = 2.0
				jz_click()
				print("click on the result returns to the title: ", screen == SC_TITLE)
				Engine.time_scale = 1.0
				get_tree().quit()
				return
			var jp := shot_path.get_file().get_basename().split("_")
			var jst := int(jp[1])
			start_jazz(jst)
			if jst == 0:
				jz_t = shot_time
				for i in 14:
					if jz_t >= 10.8 + i * 0.2:
						jz_update(0.0)
			elif jst >= 2:
				jz_beat = float(jp[2])
				for n: Array in jz_notes:
					if float(n[0]) < jz_beat:
						n[1] = 1
				jz_score = int(jz_beat) * 130
				jz_streak = int(jz_beat * 0.8)
				if jst == 3:
					jz_miss = 5
					jz_best = 77
				if jst == 4:
					jz_t = float(jp[2])
					if jz_t >= 2.6 and jz_t < 4.5:
						for i in 4:
							blood_burst(Vector2(60 + i * 60, 120), 70, false)
			shot_time = 0.3
		"cine":
			# how often a sword kill by a player-controlled Meph cuts to a cinematic
			meph_on = true
			var counts := [0, 0, 0, 0, 0, 0, 0, 0]
			var total := 4000
			for i in total:
				if i % 400 == 0:
					start_battle()
					print("   round start ", i / 400 + 1, ": selected is Meph=", sel.cls == MEPH)
				screen = SC_BATTLE
				var cf: Kid = null
				for k in kids:
					if k.team == 1:
						cf = k
				for k in kids:
					if k.team == 1:
						k.st = S_IDLE
						k.hp = 1
				slay(cf, Vector2.RIGHT)
				if screen == SC_SLAY:
					counts[slay_kind] += 1
				parts.clear()
				stains.clear()
			var any: int = counts[0] + counts[1] + counts[2] + counts[3] + counts[4] + counts[5] + counts[6] + counts[7]
			print(total, " sword kills (autoplay=", autoplay, "): cinematics=", any, " (", snappedf(100.0 * any / total, 0.1), "%)  samurai/rift/rip/snowman/pit/snakes/fireball/chain=", counts)
			get_tree().quit()
			return
		"ice":
			for lvl in [2, 0]:
				level = lvl
				start_battle()
				screen = SC_BATTLE
				for k in kids:
					k.think = 99.0
					k.has_goal = false
					k.cd = 99.0
					if k != kids[0]:
						k.pos = Vector2(300, 150)
				var ik: Kid = kids[0]
				sel = kids[1]
				instincts = false
				ik.pos = Vector2(110, 119)
				var x0 := ik.pos.x
				set_goal(ik, Vector2(138, 119))
				ik.order_t = 9.0
				var t_arrive := 0.0
				for i in 200:
					await get_tree().process_frame
					t_arrive += get_process_delta_time()
					if not ik.has_goal:
						break
				var stop_x := ik.pos.x
				await get_tree().create_timer(1.0).timeout
				print("battle ", lvl + 1, " on ice=", on_ice(Vector2(124, 119)), ": walked 28 units in ", snappedf(t_arrive, 0.01), "s, then glided ", snappedf(ik.pos.x - stop_x, 0.1), " more after stopping")
			get_tree().quit()
			return
		"gore":
			# a slay beside a barrier with an ally in the spray, then a walk through the pool
			start_battle()
			screen = SC_BATTLE
			var gm: Kid = null
			var ally: Kid = null
			for k in kids:
				k.think = 99.0
				k.has_goal = false
				k.cd = 99.0
				if k.cls == MEPH:
					gm = k
				elif k.team == 0 and ally == null:
					ally = k
			var gfoe := nearest_foe(gm)
			var gw: Dictionary = wall_pieces[0]
			var gr: Rect2 = gw["r"]
			gfoe.pos = Vector2(gr.position.x - 16.0, gr.get_center().y)
			gm.pos = gfoe.pos + Vector2(-15, 0)
			ally.pos = gfoe.pos + Vector2(8, 9)
			sel = gm
			force_slay = -1
			adm_cine = 2
			slay(gfoe, Vector2(1, 0))
			await get_tree().create_timer(1.6).timeout
			var wn := 0
			for d: Dictionary in wall_pieces:
				if d.has("st"):
					wn += d["st"].size()
			print("stains on barriers=", wn, "  specks on the ally=", ally.gore.size(), "  ground stains=", stains.size())
			var n0 := stains.size()
			ally.pos = gfoe.pos + Vector2(4, 0)
			ally.order_t = 9.0
			set_goal(ally, gfoe.pos + Vector2(-10, 45))
			await get_tree().create_timer(2.2).timeout
			var prints := []
			for stn: Array in stains:
				if stn.size() > 3:
					prints.append(snappedf(stn[3], 0.01))
			print("footprints=", prints.size(), " fading: ", prints)
			if DisplayServer.get_name() == "headless":
				get_tree().quit()
				return
		"firewall":
			# aim hellfire straight through a barrier
			start_battle()
			screen = SC_BATTLE
			var fm: Kid = null
			for k in kids:
				k.think = 99.0
				k.has_goal = false
				k.cd = 99.0
				if k.cls == MEPH:
					fm = k
			sel = fm
			var fw: Dictionary = wall_pieces[0]
			var fr_: Rect2 = fw["r"]
			fm.pos = Vector2(fr_.position.x - 40.0, fr_.get_center().y)
			demo_mouse = true
			var whole := Rect2(fr_)
			for d: Dictionary in wall_pieces:
				if (d["r"] as Rect2).grow(0.5).intersects(whole):
					whole = whole.merge(d["r"])
			fm.pos = Vector2(whole.position.x - 40.0, whole.get_center().y)
			mouse = proj(whole.get_center())
			mouse_w = unproj(mouse)
			start_spray(fm)
			await get_tree().create_timer(1.0).timeout
			var on_top := 0
			var low := 0
			for f: Dictionary in hfires:
				if not wall_at(f["p"]).is_empty():
					if float(f.get("h", 0.0)) > 0.0:
						on_top += 1
					else:
						low += 1
			print("aimed at the middle of a barrier: fires=", hfires.size(), " on it and raised to its top=", on_top, " on it but at ground level=", low)
			if DisplayServer.get_name() == "headless":
				get_tree().quit()
				return
		"slaycut", "ragefx":
			start_battle()
			screen = SC_BATTLE
			var mm: Kid = null
			for k in kids:
				if k.cls == MEPH:
					mm = k
			sel = mm
			var ff := nearest_foe(mm)
			if shot_mode == "ragefx":
				mm.pos = unproj(Vector2(210, 120))
				enrage(mm)
			else:
				mm.pos = ff.pos + Vector2(-14, 3)
				muted = false
				slay(ff, Vector2(1, 0))
				muted = true
		"rage":
			start_battle()
			screen = SC_BATTLE
			shot_mode = ""
			var m: Kid = null
			for k in kids:
				if k.cls == MEPH:
					m = k
			sel = m
			for i in 3:
				m.cd = 0.0
				m.aim = m.pos + Vector2(-20, 0)
				m.st = S_WINDUP
				m.st_t = 0.0
				await get_tree().create_timer(0.7).timeout
				print("whiff ", i + 1, ": misses=", m.misses, " enraged=", m.rage, " rage seconds left=", snappedf(m.rage_t, 0.1), " reach x", reach(m))
			m.rage_t = 0.3
			await get_tree().create_timer(0.6).timeout
			print("after timer runs out: enraged=", m.rage, " reach x", reach(m))
			get_tree().quit()
			return
		"input":
			start_battle()
			screen = SC_BATTLE
			demo_mouse = true
			mouse = Vector2(200, 100)
			sel.cd = 0.0
			shot_mode = ""
			await get_tree().create_timer(0.2).timeout
			fake_mouse(MOUSE_BUTTON_LEFT, true)
			await get_tree().create_timer(0.5).timeout
			print("charging: ", sel.st == S_CHARGE, " charge=", snappedf(sel.charge, 0.01))
			fake_mouse(MOUSE_BUTTON_LEFT, false)
			await get_tree().create_timer(0.1).timeout
			print("ball thrown: ", balls.size() > 0)
			fake_mouse(MOUSE_BUTTON_RIGHT, true)
			await get_tree().create_timer(1.0).timeout
			print("move order: goal on screen=", proj(sel.goal).round(), " moving=", sel.moving)
			fake_key(KEY_2)
			await get_tree().create_timer(0.1).timeout
			print("selected slot after pressing 2: ", sel.slot + 1)
			fake_key(KEY_SPACE)
			await get_tree().create_timer(0.1).timeout
			print("instincts after SPACE: ", instincts)
			var mate := kids[2]
			mate.has_goal = false
			mate.order_t = 0.0
			var p0 := mate.pos
			var thrown := mate.since_throw
			await get_tree().create_timer(4.0).timeout
			print("instincts off: unselected kid moved=", mate.pos.distance_to(p0) > 1.0, " threw=", mate.since_throw < thrown)
			fake_key(KEY_SPACE)
			await get_tree().create_timer(5.0).timeout
			print("instincts on: unselected kid moved=", mate.pos.distance_to(p0) > 1.0)
			set_goal(mate, unproj(Vector2(40, 170)))
			mate.order_t = 8.0
			await get_tree().create_timer(4.0).timeout
			print("instincts on, ordered kid: px from ordered spot=", snappedf(proj(mate.pos).distance_to(Vector2(40, 170)), 1.0))
			get_tree().quit()
			return
	await get_tree().create_timer(shot_time).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shot_path)
	get_tree().quit()


# ------------------------------------------------------------------ audio
func sfx(n: String) -> void:
	if sim or muted:
		return
	var pl := players[0]
	for p in players:
		if not p.playing:
			pl = p
			break
	pl.stream = snd[n]
	pl.pitch_scale = randf_range(0.93, 1.07)
	pl.play()


# ------------------------------------------------------------------ setup
func start_battle() -> void:
	kids.clear()
	balls.clear()
	parts.clear()
	texts.clear()
	pings.clear()
	obstacles.clear()
	wall_pieces.clear()
	stains.clear()
	fires.clear()
	hfires.clear()
	var lv: Dictionary = SHELTER if shelter else LEVELS[level]
	skill = lv["skill"]
	for o: Array in lv["obs"]:
		var d: Dictionary = OBS[o[0]]
		var ob := Obstacle.new()
		ob.pos = unproj(Vector2(o[1], o[2]))
		var r: Rect2 = d["rect"]
		ob.wr = Rect2(r.position + ob.pos, r.size)
		ob.h = d["h"]
		ob.tex = tex_obs.get(o[0])
		obstacles.append(ob)
		if d.has("split"):
			var sp: Vector2i = d["split"]
			var sz := Vector2(ob.wr.size.x / sp.x, ob.wr.size.y / sp.y)
			for ix in sp.x:
				for iy in sp.y:
					var pr := Rect2(ob.wr.position + Vector2(ix * sz.x, iy * sz.y), sz)
					wall_pieces.append({"r": pr, "h": ob.h, "w": ix == 0, "e": ix == sp.x - 1, "n": iy == 0, "s": iy == sp.y - 1, "key": proj(pr.get_center()).y})
	var mine: Array = squad_kids()
	var foes: Array = lv["foes"]
	for i in team_n:
		kids.append(make_kid(0, mine[i], i))
	if meph_on:
		kids.append(make_kid(0, MEPH, team_n))
	if not shelter:
		for i in team_n:
			kids.append(make_kid(1, foes[i], i))
	spawn_pet(-1)
	snakes.clear()
	mercy_t = 0.0
	sel = kids[team_n] if meph_on else kids[0]
	armed = false
	paused = false
	battle_t = 0.0
	end_t = -1.0
	result = 0
	went = false
	screen = SC_INTRO
	scr_t = 0.0


func make_kid(team: int, cls: int, slot: int) -> Kid:
	var k := Kid.new()
	k.team = team
	k.cls = cls
	k.slot = slot
	k.maxhp = CLS[cls]["hp"]
	k.hp = k.maxhp
	var s: Vector2 = SPAWNS[slot]
	if team == 1:
		s = Vector2(W - s.x, 208.0 - s.y)
	k.pos = push_out(clamp_field(unproj(s)), 4.0)
	k.face = 1 if team == 0 else -1
	k.away = team == 0
	k.think = randf_range(0.2, 1.0)
	k.cd = randf_range(0.3, 1.2)
	return k


func my_n() -> int:
	return team_n + (1 if meph_on else 0)


# ------------------------------------------------------------------ the secret guest
func enter_code() -> void:
	if meph_on:
		meph_on = false
		for k in kids:
			if k.cls == MEPH:
				kids.erase(k)
				if sel == k:
					sel = null
				break
		notice = "MEPHISTOPHELES BANISHED"
		notice_t = 2.5
		sfx("down")
		return
	if sel != null and sel.st == S_CHARGE:
		sel.st = S_IDLE
	armed = false
	cut_return = screen
	screen = SC_CUT
	cut_t = 0.0
	cut_roared = false
	sfx("rumble")


func finish_cut() -> void:
	meph_on = true
	screen = cut_return
	notice = "MEPHISTOPHELES JOINS YOUR SQUAD"
	notice_t = 3.0
	if (screen == SC_BATTLE or screen == SC_INTRO) and end_t < 0.0:
		var m := make_kid(0, MEPH, team_n)
		kids.append(m)
		for i in 14:
			fires.append({"p": m.pos + Vector2.from_angle(TAU * i / 14.0) * randf_range(4.0, 12.0), "t": 0.0})
		say(m.pos + Vector2(0, -8), "HE RISES!", c_red)
		# he arrives under your control
		change_sel(m)


# Sprite sheets keep the Squire in the sixth slot.
func crow(cls: int) -> int:
	if cls >= PERSON:
		return cls - 1
	return 5 if cls == KNIGHT else cls


func is_person(k: Kid) -> bool:
	return k.cls >= PERSON


# which of the two outfits on the sheet
func tm(k: Kid) -> int:
	return k.pal if k.pal >= 0 else k.team


# ------------------------------------------------------------------ the shelter
func sh_spot() -> Vector2:
	for i in 30:
		var w := clamp_field(unproj(Vector2(randf_range(40, 290), randf_range(62, 176))))
		if not in_wall(w):
			return w
	return clamp_field(unproj(Vector2(160, 120)))


func sh_door() -> Vector2:
	return clamp_field(unproj(Vector2(268, 40)))


func add_person(w: Vector2) -> Kid:
	var n := 0
	for k in kids:
		if k.team == 1:
			n += 1
	var k2 := make_kid(1, PERSON + randi() % 4, 0)
	k2.slot = n
	k2.pal = randi() % 2
	k2.revives = 0
	k2.pos = w
	k2.cd = randf_range(0.6, 2.0)
	k2.think = randf_range(0.2, 3.0)
	k2.face = 1 if randf() < 0.5 else -1
	kids.append(k2)
	return k2


func start_shelter() -> void:
	shelter = true
	run.clear()
	sh_hostile = false
	sh_wave = 36
	sh_next = 5.0
	sh_intro_t = 3.4
	level = 0
	meph_on = true
	start_battle()
	screen = SC_BATTLE
	scr_t = 0.0
	# the squad comes in by the door end of the room
	var j := 0
	for k in kids:
		if k.team == 0:
			k.pos = clamp_field(unproj(Vector2(250.0 - j * 15.0, 60.0 + (j % 2) * 12.0)))
			k.face = -1
			k.away = false
			if k.cls == MEPH:
				k.pos = clamp_field(unproj(Vector2(262, 52)))
			j += 1
	for i in 5:
		# the food line, facing the counter
		var q := add_person(clamp_field(unproj(Vector2(52.0 + i * 15.0, 58.0))))
		q.queue = true
		q.face = -1
	for i in 16:
		add_person(sh_spot())
	if not muted:
		music.play()


func sh_alarm() -> void:
	if not shelter or sh_hostile or end_t >= 0.0:
		return
	sh_hostile = true
	sfx("gasp")
	shake_t = 0.3
	shake_amp = 2.0
	var n := 0
	for k in kids:
		if is_person(k) and up(k):
			k.queue = false
			k.cd = randf_range(0.3, 1.6)
			if n < 5:
				say(k.pos, SH_ALARM[n % SH_ALARM.size()], c_yellow)
			n += 1


func shelter_update(dt: float) -> void:
	if sh_intro_t > 0.0:
		var was := sh_intro_t
		sh_intro_t -= dt
		for k in kids:
			if k.cls == MEPH:
				# a long look round the room, then the sword comes out
				k.face = -1 if fmod(sh_intro_t, 1.0) < 0.5 else 1
				if was > 1.2 and sh_intro_t <= 1.2:
					k.face = -1
					sfx("shing")
					say(k.pos, "HEH.", c_red)
	if end_t >= 0.0:
		return
	sh_next -= dt
	if sh_next <= 0.0 and sh_wave > 0:
		sh_wave -= 1
		# no telling when the next one turns up, or which way they come in
		sh_next = randf_range(0.5, 1.6) if randf() < 0.35 else randf_range(2.0, 5.0)
		var side := randi() % 3
		var from := sh_door()
		if side == 1:
			from = clamp_field(unproj(Vector2(8, randf_range(74, 176))))
		elif side == 2:
			from = clamp_field(unproj(Vector2(randf_range(30, 290), 186)))
		var np := add_person(from)
		np.face = 1 if side == 1 else -1
		set_goal(np, sh_spot())
		say(np.pos, SH_DOOR[randi() % SH_DOOR.size()], c_white)
		sfx("select")


func person_ai(k: Kid, dt: float) -> void:
	if not sh_hostile:
		if k.queue:
			return
		k.think -= dt
		if k.think <= 0.0:
			k.think = randf_range(2.0, 6.0)
			var r := randf()
			if r < 0.55:
				set_goal(k, k.pos + Vector2.from_angle(randf() * TAU) * randf_range(15.0, 50.0))
			elif r < 0.75 and texts.size() < 4:
				say(k.pos, SH_CHAT[randi() % SH_CHAT.size()], Color(0.85, 0.9, 1.0))
		return
	var foe := nearest_foe(k)
	if foe == null:
		return
	var d := k.pos.distance_to(foe.pos)
	if k.cd <= 0.0 and d <= 13.0:
		k.aim = foe.pos
		k.st = S_WINDUP
		k.st_t = 0.0
		look(k, foe.pos - k.pos)
	elif d > 9.0:
		set_goal(k, foe.pos - (foe.pos - k.pos).normalized() * 7.0)


func person_stab(k: Kid) -> void:
	k.cd = float(CLS[k.cls]["cd"]) * randf_range(0.8, 1.3)
	sfx("throw")
	var dir := (k.aim - k.pos).normalized()
	for o in kids:
		if o.team == k.team or not up(o):
			continue
		var to := o.pos - k.pos
		var l := to.length()
		if l <= 15.0 and (l < 5.0 or dir.dot(to / l) > 0.1):
			if o.cls == MEPH and randf() < 0.35:
				# his hide turns half of them
				say(o.pos, "CLANG!", c_grey)
				continue
			var b := Ball.new()
			b.a = k.pos
			b.b = k.pos + (to if l > 0.5 else dir)
			b.cls = k.cls
			b.team = k.team
			hit(o, b, 1)
			return


func draw_table(os: Vector2) -> void:
	draw_rect(Rect2(os.x - 17, os.y - 3, 3, 5), Color(0.25, 0.14, 0.1))
	draw_rect(Rect2(os.x + 14, os.y - 3, 3, 5), Color(0.25, 0.14, 0.1))
	draw_rect(Rect2(os.x - 19, os.y - 15, 38, 13), c_dark)
	draw_rect(Rect2(os.x - 18, os.y - 14, 36, 9), Color(0.72, 0.5, 0.3))
	draw_rect(Rect2(os.x - 18, os.y - 5, 36, 2), Color(0.5, 0.32, 0.2))
	for i in 3:
		draw_rect(Rect2(os.x - 14 + i * 11, os.y - 12, 6, 4), Color(0.93, 0.93, 0.9))
		draw_rect(Rect2(os.x - 13 + i * 11, os.y - 11, 4, 2), Color(0.8, 0.45, 0.2) if i != 1 else Color(0.5, 0.7, 0.3))


func draw_shelter_bg() -> void:
	# floorboards
	draw_rect(Rect2(0, 0, W, HUD_Y), Color(0.62, 0.45, 0.3))
	for i in 17:
		var y := 30.0 + i * 10.0
		draw_rect(Rect2(0, y, W, 1), Color(0.5, 0.35, 0.23))
		for j in 5:
			draw_rect(Rect2(fposmod(j * 71.0 + i * 37.0, 320.0), y + 1, 1, 9), Color(0.54, 0.38, 0.25))
	# back wall
	draw_rect(Rect2(0, 0, W, 30), Color(0.8, 0.76, 0.62))
	draw_rect(Rect2(0, 20, W, 10), Color(0.45, 0.55, 0.5))
	draw_rect(Rect2(0, 29, W, 2), Color(0.3, 0.22, 0.18))
	for i in 3:
		var wx := 150.0 + i * 36.0
		draw_rect(Rect2(wx, 4, 22, 14), c_dark)
		draw_rect(Rect2(wx + 1, 5, 20, 12), Color(0.2, 0.26, 0.45))
		draw_rect(Rect2(wx + 10, 5, 1, 12), c_dark)
		for j in 5:
			var ph := fposmod(battle_t * 0.5 + j * 0.23 + i * 0.4, 1.0)
			draw_rect(Rect2(wx + 2 + fposmod(j * 7.0, 18.0), 5 + ph * 11.0, 1, 1), c_white)
	# the door they keep coming in by
	draw_rect(Rect2(258, 0, 26, 30), c_dark)
	draw_rect(Rect2(260, 2, 22, 28), Color(0.45, 0.28, 0.18))
	draw_rect(Rect2(277, 16, 2, 2), Color(0.95, 0.8, 0.3))
	draw_rect(Rect2(256, 30, 30, 4), Color(0.4, 0.5, 0.42))
	txt("EXIT", 271, 21, Color(0.9, 0.3, 0.25), 1, 1)
	# the serving counter, with a hatch through to the kitchen
	draw_rect(Rect2(14, 2, 120, 18), c_dark)
	draw_rect(Rect2(16, 4, 116, 14), Color(0.3, 0.26, 0.24))
	txt("HOT FOOD", 74, 7, Color(1.0, 0.85, 0.4), 1, 1)
	draw_rect(Rect2(10, 24, 128, 16), c_dark)
	draw_rect(Rect2(11, 25, 126, 8), Color(0.75, 0.76, 0.8))
	draw_rect(Rect2(11, 33, 126, 6), Color(0.5, 0.52, 0.58))
	for i in 5:
		draw_rect(Rect2(20 + i * 24, 22, 12, 6), Color(0.3, 0.3, 0.36))
		draw_rect(Rect2(21 + i * 24, 21, 10, 2), [Color(0.8, 0.45, 0.2), Color(0.5, 0.7, 0.3), Color(0.9, 0.8, 0.5)][i % 3])
		var st := fposmod(battle_t * 0.8 + i * 0.3, 1.0)
		draw_rect(Rect2(25 + i * 24, 19 - st * 7.0, 1, 2), Color(1, 1, 1, 0.5 * (1.0 - st)))


# ------------------------------------------------------------------ the profile on this PC: who has been taken out
func load_stats() -> void:
	for a in OS.get_cmdline_user_args():
		# test runs keep their own tally
		if a.begins_with("shot=") or a.begins_with("sim="):
			stat_file = "user://stats_test.cfg"
		if a.contains("statspanel"):
			stats_on = true
	var cf := ConfigFile.new()
	if cf.load(stat_file) == OK and cf.has_section("kills"):
		for k in cf.get_section_keys("kills"):
			stats[k] = int(cf.get_value("kills", k, 0))


func tally(key: String, n: int = 1) -> void:
	if sim:
		return
	run[key] = int(run.get(key, 0)) + n
	stats[key] = int(stats.get(key, 0)) + n
	var cf := ConfigFile.new()
	for k: String in stats:
		cf.set_value("kills", k, stats[k])
	cf.save(stat_file)


# the run ends on any loss, on the last battle, and after the shelter
func run_over() -> bool:
	return result <= 0 or shelter or level + 1 >= LEVELS.size()


func draw_run_summary() -> void:
	draw_rect(Rect2(44, 15, 232, 172), c_dark)
	draw_rect(Rect2(46, 17, 228, 168), Color(0.07, 0.08, 0.2, 0.96))
	var head := "VICTORY!" if result > 0 else "SNOWED UNDER!"
	if shelter:
		head = "NOBODY LEFT." if result > 0 else "OVERWHELMED!"
	txto(head, 160, 21, c_yellow if result > 0 and not shelter else (c_red if result > 0 else c_blue), 2, 1, c_dark)
	txt("THIS RUN: %d BATTLE%s WON" % [int(run.get("won", 0)), "" if int(run.get("won", 0)) == 1 else "S"], 160, 40, c_grey, 1, 1)
	var total := 0
	for r: Array in STAT_ROWS:
		total += int(run.get(r[0], 0))
	var y := 53
	txt("ELIMINATIONS", 58, y, c_yellow)
	txt("%d" % total, 262, y, c_yellow, 1, 2)
	y += 10
	draw_rect(Rect2(56, y - 2, 208, 1), c_grey)
	for r: Array in STAT_ROWS:
		var n := int(run.get(r[0], 0))
		if n > 0:
			txt(r[1], 64, y, c_white)
			txt("%d" % n, 262, y, c_white, 1, 2)
			y += 10
	if total == 0:
		txt("NOBODY AT ALL", 64, y, c_grey)
		y += 10
	y += 4
	txt("HOW IT WAS DONE", 58, y, c_yellow)
	y += 10
	draw_rect(Rect2(56, y - 2, 208, 1), c_grey)
	var any := false
	for m: Array in [["m_ball", "SNOWBALLS"], ["m_ssword", "SNOW SWORD"], ["m_sword", "MEPH'S FLAMING SWORD"], ["m_fire", "HELLFIRE"]]:
		var n2 := int(run.get(m[0], 0))
		if n2 > 0:
			any = true
			txt(m[1], 64, y, c_white)
			txt("%d" % n2, 262, y, c_white, 1, 2)
			y += 10
	if int(run.get("fin", 0)) > 0:
		txt("  AS CINEMATIC FINISHERS", 64, y, c_red)
		txt("%d" % int(run.get("fin", 0)), 262, y, c_red, 1, 2)
		y += 10
	if not any:
		txt("NOTHING LANDED", 64, y, c_grey)
	if fmod(scr_t, 0.9) < 0.6:
		var msg := "CLICK TO TRY AGAIN"
		if result > 0:
			msg = "CLICK TO CONTINUE"
		txts(msg, 160, 174, c_white, 1, 1)


# which heading a takedown goes under
func tally_kid(o: Kid, was_snow: bool) -> void:
	if was_snow:
		tally("snowman")
	elif is_person(o):
		tally("folk")
	elif o.team == 1:
		tally("rascal")


func draw_stats() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(52, 18, 216, 194), c_dark)
	draw_rect(Rect2(54, 20, 212, 190), Color(0.14, 0.03, 0.07))
	txto("KILL STATS", 160, 24, c_red, 2, 1, c_dark)
	txt("THIS PC'S PROFILE", 160, 43, c_grey, 1, 1)
	var total := 0
	for r: Array in STAT_ROWS:
		total += int(stats.get(r[0], 0))
	txt("OVERALL", 66, 56, c_yellow)
	txt("%d" % total, 254, 56, c_yellow, 1, 2)
	draw_rect(Rect2(64, 66, 192, 1), c_grey)
	var y := 71
	for r: Array in STAT_ROWS:
		txt(r[1], 66, y, c_white)
		txt("%d" % int(stats.get(r[0], 0)), 254, y, c_white, 1, 2)
		y += 11
	draw_rect(Rect2(64, y, 192, 1), c_grey)
	txt("OF THOSE, BY MEPH", 66, y + 5, c_red)
	txt("%d" % int(stats.get("meph", 0)), 254, y + 5, c_red, 1, 2)
	txt("CINEMATIC FINISHERS", 66, y + 16, c_red)
	txt("%d" % int(stats.get("fin", 0)), 254, y + 16, c_red, 1, 2)
	txt("TAB OR CLICK: CLOSE", 160, 198, c_grey, 1, 1)


# ------------------------------------------------------------------ Ctrl+A P: the garden, then a quiet night in
# stages: 0 intro, 1 rules, 2 watering, 3 withered, 4 in bloom, 5 bedroom, 6 pillow fight, 7 how it ends, 8 card
const GA_HOLES := [Vector2(22, 104), Vector2(298, 100), Vector2(20, 186), Vector2(300, 184), Vector2(160, 88), Vector2(160, 212)]


func start_gard(stage: int) -> void:
	screen = SC_GARD
	meph_on = true
	armed = false
	cparts.clear()
	cstains.clear()
	ddp_bodies.clear()
	ga_set(stage)


func ga_set(stage: int) -> void:
	ga_stage = stage
	ga_t = 0.0
	if stage <= 2:
		ga_plants.clear()
		for i in 6:
			ga_plants.append({"p": Vector2(80 + (i % 3) * 80, 126 + (i / 3) * 52), "g": 0.08 if stage == 2 else 0.5, "w": 0.75, "wi": 0.0})
		ga_sq.clear()
		ga_fx.clear()
		ga_peek = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
		ga_mp = Vector2(110, 140)
		ga_face = 1
		ga_goal = -1
		ga_time = 0.0
		ga_next = 4.0
		ga_first = 0
		ga_burns = 0
		ga_cs = -1.0
	elif stage == 3:
		sfx("lose")
	elif stage == 4:
		sfx("win")
	elif stage == 5:
		cparts.clear()
		cstains.clear()
		ga_fe.clear()
	elif stage == 6:
		ga_cl.clear()
		ga_cln = 0
		ga_e = 0.6
		ga_pt = 0.0
		ga_taps = 0
		ga_sw = 0.0
	elif stage == 7:
		ga_big = ga_pt >= 30.0
		stats["hi_pillow"] = maxi(int(stats.get("hi_pillow", 0)), ga_score())
		tally("pillow_fights")
		sfx("down")


func ga_score() -> int:
	return int(ga_pt * 10.0) * 10 + ga_taps


# where the camera is during the opening: [zoom, what it is looking at]
func ga_cam() -> Array:
	var t := ga_t
	var m := Vector2(110, 104)
	var q := Vector2(250, 150)
	var e0 := smoothstep(0.0, 1.6, t)
	var z := lerpf(1.0, 2.0, e0)
	var f := Vector2(160, 112).lerp(m, e0)
	if t >= 3.4:
		var e1 := smoothstep(3.4, 4.4, t)
		f = m.lerp(q, e1)
		z = lerpf(2.0, 3.5, e1)
	if t >= 6.6:
		var e2 := smoothstep(6.6, 7.4, t)
		f = q.lerp(Vector2(110, 100), e2)
		z = lerpf(3.5, 2.6, e2)
	return [z, f]


func ga_keydown(key: int) -> void:
	if key == KEY_ESCAPE:
		screen = SC_TITLE
		scr_t = 0.0
	elif key == KEY_SPACE and ga_stage == 6:
		ga_taps += 1
		ga_e = minf(1.0, ga_e + 0.12)
		ga_sw += 1.0
		for i in 2:
			ga_fe.append({"p": Vector2(160 + randf_range(-20, 20), 120 + randf_range(-10, 10)), "v": Vector2(randf_range(-60, 60), randf_range(-90, -20)), "l": randf_range(0.8, 1.6)})
	elif key == KEY_SPACE or key == KEY_ENTER:
		if ga_stage != 2:
			ga_click()


func ga_burn(i: int) -> void:
	var q: Dictionary = ga_sq[i]
	ga_fx.append({"p": q["p"], "t": 0.0})
	ga_sq.remove_at(i)
	tally("squinnie")
	tally("meph")
	sfx("fire")
	shake_t = 0.12
	shake_amp = 2.0
	if ga_first == 1:
		ga_first = 2
	ga_burns += 1
	if ga_burns % 5 == 0 and not autoplay:
		# every fifth one gets a moment to itself
		ga_cs = 0.0
		ga_csq = (ga_burns / 5 - 1 + randi() % 3) % GA_LAST.size()
		ga_fx.pop_back()
		sfx("gasp")


func ga_click() -> void:
	match ga_stage:
		0:
			if ga_t > 0.5:
				ga_set(1)
		1:
			if ga_t > 0.4:
				ga_set(2)
		2:
			if ga_cs >= 0.0:
				if ga_cs > 0.5:
					ga_cs = -1.0
				return
			for i in ga_sq.size():
				if ((ga_sq[i]["p"] as Vector2) + Vector2(0, -4)).distance_to(mouse) < 14.0:
					ga_face = 1 if (ga_sq[i]["p"] as Vector2).x > ga_mp.x else -1
					ga_burn(i)
					return
			for i in ga_plants.size():
				if ((ga_plants[i]["p"] as Vector2) + Vector2(0, -12)).distance_to(mouse) < 26.0:
					ga_goal = i
					return
		3:
			if ga_t > 1.0:
				ga_set(2)
		4:
			if ga_t > 1.0:
				ga_set(5)
		5:
			if ga_t > 0.5:
				ga_set(6)
		7:
			if ga_t > 1.5:
				ga_stage = 8
				ga_t = 0.0
		8:
			if ga_t > 0.8:
				screen = SC_TITLE
				scr_t = 0.0


func ga_update(dt: float) -> void:
	ga_t += dt
	gore_step(dt)
	var i := ga_fe.size() - 1
	while i >= 0:
		var fe: Dictionary = ga_fe[i]
		fe["p"] = (fe["p"] as Vector2) + (fe["v"] as Vector2) * dt
		fe["v"] = (fe["v"] as Vector2) * (1.0 - 1.5 * dt) + Vector2(sin(ga_t * 5.0 + i) * 30.0, 60.0) * dt
		fe["l"] = float(fe["l"]) - dt
		if float(fe["l"]) <= 0.0:
			ga_fe.remove_at(i)
		i -= 1
	i = ga_fx.size() - 1
	while i >= 0:
		ga_fx[i]["t"] = float(ga_fx[i]["t"]) + dt
		if float(ga_fx[i]["t"]) > 6.0:
			ga_fx.remove_at(i)
		i -= 1
	for cl: Dictionary in ga_cl:
		cl["t"] = float(cl["t"]) + dt
		if (cl["v"] as Vector2) != Vector2.ZERO:
			cl["p"] = (cl["p"] as Vector2) + (cl["v"] as Vector2) * dt
			cl["v"] = (cl["v"] as Vector2) + Vector2(0, 300.0 * dt)
			cl["r"] = float(cl["r"]) + float(cl["w"]) * dt
			var cp: Vector2 = cl["p"]
			if cp.x < 12.0 or cp.x > 308.0:
				cl["v"] = Vector2(-(cl["v"] as Vector2).x, (cl["v"] as Vector2).y)
				cl["p"] = Vector2(clampf(cp.x, 12.0, 308.0), cp.y)
			if (cl["v"] as Vector2).y > 0.0 and cp.y >= float(cl["gy"]):
				cl["v"] = Vector2.ZERO
	match ga_stage:
		0:
			if ga_t >= 10.2:
				ga_set(1)
		2:
			if ga_cs >= 0.0:
				var cw := ga_cs
				ga_cs += dt
				if cw < 2.1 and ga_cs >= 2.1:
					sfx("fire")
					shake_t = 0.4
					shake_amp = 2.0
				if cw < 3.3 and ga_cs >= 3.3:
					sfx("down")
				if ga_cs >= 5.0:
					ga_cs = -1.0
			else:
				ga_game(dt * (0.18 if ga_first == 1 else 1.0))
		4:
			if ga_t >= 4.0:
				ga_set(5)
		5:
			if ga_t >= 7.5:
				ga_set(6)
		6:
			if autoplay and randf() < dt * (2.0 + ga_pt * 0.1):
				ga_keydown(KEY_SPACE)
			if ga_taps > 0:
				ga_pt += dt
				ga_e -= dt * 0.12 * (1.0 + 0.165 * ga_pt)
				if ga_pt >= 4.0 + ga_cln * 4.5:
					# something else comes loose from the laundry
					ga_cl.append({"p": Vector2(163 + randf_range(-14, 14), 120), "v": Vector2(randf_range(-110, 110), randf_range(-210, -150)), "r": 0.0, "w": randf_range(-7.0, 7.0), "k": ga_cln % 4, "gy": randf_range(140, 206), "t": 0.0})
					ga_cln += 1
					sfx("throw")
				if ga_e <= 0.0:
					ga_set(7)
		7:
			if ga_big and ga_t < 1.6 and int((ga_t - dt) / 0.2) != int(ga_t / 0.2):
				blood_burst(Vector2(160, 130), 170, true)
				blood_burst(Vector2(160, 120), 90, false)
				sfx("slash" if int(ga_t / 0.2) % 2 == 0 else "hit")
				shake_t = 0.3
				shake_amp = 5.0
				for j in 30:
					ga_fe.append({"p": Vector2(160, 130), "v": Vector2.from_angle(randf() * TAU) * randf_range(40, 200), "l": randf_range(1.0, 3.0)})
			if ga_t >= 7.0:
				ga_stage = 8
				ga_t = 0.0


func ga_game(dt: float) -> void:
	ga_time += dt
	# him and his watering can
	if ga_goal >= 0:
		var pl: Dictionary = ga_plants[ga_goal]
		var to := (pl["p"] as Vector2) + Vector2(-20, 4) - ga_mp
		if to.length() > 2.0:
			ga_mp += to.normalized() * minf(to.length(), 100.0 * dt)
			if absf(to.x) > 1.0:
				ga_face = 1 if to.x > 0.0 else -1
		else:
			ga_face = 1
			pl["w"] = minf(1.0, float(pl["w"]) + dt * 2.4)
			if float(pl["w"]) >= 1.0:
				ga_goal = -1
	# the plants
	var drain := 0.052 + ga_time * 0.0005
	var done := 0
	for pi in ga_plants.size():
		var p2: Dictionary = ga_plants[pi]
		if float(p2["g"]) >= 1.0:
			done += 1
			p2["w"] = 1.0
			p2["wi"] = 0.0
			continue
		p2["w"] = maxf(0.0, float(p2["w"]) - drain * dt)
		if float(p2["w"]) > 0.2:
			p2["g"] = minf(1.0, float(p2["g"]) + dt / 58.0)
			p2["wi"] = maxf(0.0, float(p2["wi"]) - dt * 0.2)
		elif float(p2["w"]) <= 0.0:
			p2["wi"] = float(p2["wi"]) + dt / 15.0
		if float(p2["wi"]) >= 1.0:
			ga_won = false
			ga_set(3)
			return
	if done == ga_plants.size():
		ga_won = true
		ga_set(4)
		return
	# the squinnies: first just looking, then helping themselves
	for h in 6:
		ga_peek[h] = float(ga_peek[h]) - dt
	if randf() < dt * 0.7:
		var hh := randi() % 6
		if float(ga_peek[hh]) < -1.0:
			ga_peek[hh] = randf_range(1.2, 2.4)
	if ga_time >= 12.0:
		ga_next -= dt
		if ga_next <= 0.0 and ga_first != 1:
			ga_next = maxf(1.5, 5.0 - ga_time * 0.055)
			var open: Array = []
			for pi in ga_plants.size():
				if float(ga_plants[pi]["g"]) < 1.0:
					open.append(pi)
			var hole: Vector2 = GA_HOLES[randi() % 6]
			ga_sq.append({"p": hole, "to": open[randi() % open.size()], "eat": false})
			sfx("select")
			if ga_first == 0:
				ga_first = 1
	var si := ga_sq.size() - 1
	while si >= 0:
		var q: Dictionary = ga_sq[si]
		var tp: Dictionary = ga_plants[int(q["to"])]
		var dest := (tp["p"] as Vector2) + Vector2(14, 3)
		var to2 := dest - (q["p"] as Vector2)
		if to2.length() > 2.0:
			q["p"] = (q["p"] as Vector2) + to2.normalized() * minf(to2.length(), 58.0 * dt)
			q["eat"] = false
		else:
			q["eat"] = true
			tp["wi"] = float(tp["wi"]) + dt * 0.07
			tp["w"] = maxf(0.0, float(tp["w"]) - dt * 0.08)
			if float(tp["g"]) >= 1.0:
				ga_sq.remove_at(si)
		si -= 1
	if autoplay:
		# the test gardener: burn on sight, water whatever is driest
		if ga_sq.size() > 0 and randf() < dt * 4.0:
			ga_burn(0)
		if ga_goal < 0:
			var low := 0.75
			for pi in ga_plants.size():
				if float(ga_plants[pi]["g"]) < 1.0 and float(ga_plants[pi]["w"]) < low:
					low = float(ga_plants[pi]["w"])
					ga_goal = pi


# A thirteen-lined ground squirrel: stripes, dots, and an eye on the vegetables.
func squinnie(at: Vector2, face: float, sc: float, t: float, head_only: bool) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(sc * face, sc))
	var tan := Color(0.74, 0.56, 0.34)
	var dk := Color(0.34, 0.22, 0.12)
	var cream := Color(0.96, 0.9, 0.72)
	if not head_only:
		draw_rect(Rect2(-13, -5, 7, 2), dk)
		draw_rect(Rect2(-8, -7, 13, 7), c_dark)
		draw_rect(Rect2(-7, -6, 11, 5), tan)
		for i in 3:
			draw_rect(Rect2(-7, -6 + i * 2, 11, 1), dk)
			for j in 4:
				draw_rect(Rect2(-6 + j * 3 + (i % 2), -6 + i * 2, 1, 1), cream)
		var st := int(t * 14.0) % 2
		draw_rect(Rect2(-6 + st, -1, 2, 2), dk)
		draw_rect(Rect2(1 - st, -1, 2, 2), dk)
	draw_rect(Rect2(2, -11, 8, 8), c_dark)
	draw_rect(Rect2(3, -10, 6, 6), tan)
	draw_rect(Rect2(3, -12, 2, 2), dk)
	draw_rect(Rect2(5, -6, 4, 2), cream)
	draw_rect(Rect2(6, -9, 2, 2), c_dark)
	draw_rect(Rect2(6, -9, 1, 1), c_white)
	draw_rect(Rect2(9, -7, 1, 1), c_dark)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func squinnie_bones(at: Vector2, sc: float) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(sc, sc))
	var bone := Color(0.94, 0.92, 0.84)
	# tail, spine, ribs, legs
	for i in 4:
		draw_rect(Rect2(-13 + i * 2, -5 + (i % 2), 1, 1), bone)
	draw_rect(Rect2(-7, -6, 11, 1), bone)
	for i in 4:
		draw_rect(Rect2(-5 + i * 3, -5, 1, 4), bone)
	draw_rect(Rect2(-6, -2, 1, 3), bone)
	draw_rect(Rect2(1, -2, 1, 3), bone)
	draw_rect(Rect2(-7, 0, 2, 1), bone)
	draw_rect(Rect2(0, 0, 2, 1), bone)
	# skull
	draw_rect(Rect2(3, -10, 6, 6), bone)
	draw_rect(Rect2(8, -7, 2, 2), bone)
	draw_rect(Rect2(6, -9, 2, 2), c_dark)
	draw_rect(Rect2(5, -5, 4, 1), c_dark)
	draw_rect(Rect2(6, -4, 1, 1), bone)
	draw_rect(Rect2(8, -4, 1, 1), bone)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# every fifth squinnie: last words, the fire, and what the fire leaves
func draw_sq_cut() -> void:
	var c := ga_cs
	var gt := Time.get_ticks_msec() / 1000.0
	draw_rect(Rect2(0, 0, W, H), Color(0.3, 0.5, 0.28))
	for i in 30:
		draw_rect(Rect2(fposmod(i * 71.0, 320.0), 150.0 + fposmod(i * 37.0, 70.0), 8, 2), Color(0.24, 0.42, 0.24))
	draw_rect(Rect2(0, 0, W, 150), Color(0.42, 0.62, 0.5))
	var zoom := lerpf(2.0, 8.0, smoothstep(0.0, 0.5, c))
	var at := Vector2(150, 178)
	oval(at + Vector2(0, 2), 9.0 * zoom, 2.0 * zoom, Color(0, 0, 0, 0.3))
	var burn := clampf((c - 2.1) / 1.2, 0.0, 1.0)
	if c < 3.3:
		squinnie(at + Vector2(roundf(sin(gt * 40.0) * (1.0 + burn * 3.0)), 0), 1.0, zoom, 0.0, false)
		if burn > 0.0:
			# going black from the feet up
			draw_rect(Rect2(at.x - 14.0 * zoom, at.y - 13.0 * zoom * burn, 26.0 * zoom, 13.0 * zoom * burn + 4.0), Color(0.06, 0.04, 0.04, 0.85))
		if c >= 0.6 and c < 2.1:
			# one tear
			var tu := fposmod((c - 0.6) / 0.9, 1.0)
			draw_rect(Rect2(at.x + 6.0 * zoom, at.y - 7.0 * zoom + tu * 4.0 * zoom, zoom * 0.5, zoom), Color(0.5, 0.8, 1.0))
	else:
		squinnie_bones(at, zoom)
		for i in 5:
			var sm := fposmod(gt * 0.4 + i * 0.2, 1.0)
			oval(Vector2(at.x - 30.0 + i * 18.0, at.y - 60.0 - sm * 70.0), 8.0 + sm * 10.0, 6.0 + sm * 8.0, Color(0.2, 0.18, 0.2, 0.5 * (1.0 - sm)))
	# the fire: licking at first, then everything
	var fh := 12.0 + clampf(c / 2.1, 0.0, 1.0) * 26.0
	if c >= 2.1:
		fh = 190.0 * (1.0 - clampf((c - 3.1) / 0.9, 0.0, 1.0))
	if fh > 2.0:
		fire_column(at + Vector2(0, 6), 150.0 if c >= 2.1 else 110.0, fh, gt)
		flame_row(at + Vector2(0, 8), 190.0, minf(fh, 40.0), gt * 1.3, 2.0)
	if c >= 0.5 and c < 2.2:
		bubble(GA_LAST[ga_csq], 196, 70, c_dark)
	var fl := 1.0 - absf(c - 2.1) / 0.15
	if fl > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.9, 0.6, fl))
	draw_rect(Rect2(0, 0, W, 14), Color.BLACK)
	draw_rect(Rect2(0, H - 14, W, 14), Color.BLACK)


func ga_plant(pl: Dictionary, t: float) -> void:
	var p: Vector2 = pl["p"]
	var g: float = pl["g"]
	var wi: float = clampf(float(pl["wi"]), 0.0, 1.0)
	var wet: float = pl["w"]
	draw_rect(Rect2(p.x - 22, p.y - 3, 44, 10), c_dark)
	draw_rect(Rect2(p.x - 21, p.y - 2, 42, 8), Color(0.42, 0.27, 0.16).lerp(Color(0.26, 0.17, 0.12), wet))
	var green := Color(0.25, 0.7, 0.3).lerp(Color(0.6, 0.5, 0.2), wi)
	var h := 5.0 + g * 30.0
	var lean := wi * 12.0 + sin(t * 2.0 + p.x) * 1.0
	var top := p + Vector2(lean, -h * (1.0 - wi * 0.35))
	draw_line(p, top, green.darkened(0.2), 3.0)
	var nl := int(g * 4.0) + 1
	for i in nl:
		var lp := p.lerp(top, (i + 1.0) / (nl + 1.0))
		var sd := -1.0 if i % 2 == 0 else 1.0
		draw_rect(Rect2(lp.x + (sd * 7.0 if sd < 0.0 else 1.0), lp.y - 1 + wi * 3.0, 7, 3), green)
	if g > 0.55:
		# the tomato, redder as it ripens
		var r := 2.0 + (g - 0.55) * 9.0
		oval(top + Vector2(0, 1), r, r, Color(0.5, 0.7, 0.2).lerp(Color(0.92, 0.15, 0.12), clampf((g - 0.6) / 0.4, 0.0, 1.0)).lerp(Color(0.4, 0.3, 0.15), wi))
		draw_rect(Rect2(top.x - 1, top.y - r, 3, 2), green)
	if g < 1.0:
		draw_rect(Rect2(p.x - 15, p.y + 9, 30, 4), c_dark)
		draw_rect(Rect2(p.x - 14, p.y + 10, roundf(28.0 * wet), 2), Color(0.3, 0.6, 1.0) if wet > 0.2 else c_red)
		if wi > 0.05:
			draw_rect(Rect2(p.x - 14, p.y + 13, roundf(28.0 * wi), 1), Color(0.8, 0.6, 0.1))
			if wi > 0.5 and int(t * 5.0) % 2 == 0:
				txto("!", p.x, p.y - h - 14, c_red, 1, 1, c_dark)
	elif int(t * 3.0 + p.x) % 3 == 0:
		draw_rect(Rect2(top.x + 5, top.y - 5, 1, 3), c_white)
		draw_rect(Rect2(top.x + 4, top.y - 4, 3, 1), c_white)


func ga_meph(at: Vector2, fr: int, face: int, sc: float, can: bool, t: float) -> void:
	ddp_meph(at, fr, face, sc, false, t, false)
	draw_set_transform(at.round(), 0.0, Vector2(sc * face, sc))
	# straw hat
	draw_rect(Rect2(-17, -40, 34, 3), Color(0.86, 0.72, 0.36))
	draw_rect(Rect2(-17, -38, 34, 1), Color(0.66, 0.52, 0.24))
	draw_rect(Rect2(-9, -46, 18, 6), Color(0.92, 0.8, 0.44))
	draw_rect(Rect2(-9, -42, 18, 2), Color(0.8, 0.2, 0.2))
	if can:
		draw_rect(Rect2(14, -24, 10, 8), c_dark)
		draw_rect(Rect2(15, -23, 8, 6), Color(0.5, 0.62, 0.7))
		draw_line(Vector2(23, -20), Vector2(30, -25), Color(0.5, 0.62, 0.7), 2.0)
		for i in 5:
			var ph := fposmod(t * 3.0 + i * 0.2, 1.0)
			draw_rect(Rect2(30 + ph * 5.0 + (i % 2) * 2, -24 + ph * 22.0, 1, 3), Color(0.4, 0.7, 1.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_garden_bg(dead: bool) -> void:
	draw_rect(Rect2(0, 0, W, 64), Color(0.5, 0.78, 0.98) if not dead else Color(0.5, 0.52, 0.6))
	oval(Vector2(60, 22), 22.0, 8.0, c_white)
	oval(Vector2(230, 34), 28.0, 9.0, c_white)
	draw_rect(Rect2(0, 64, W, 160), Color(0.4, 0.68, 0.36) if not dead else Color(0.5, 0.5, 0.3))
	for i in 40:
		draw_rect(Rect2(fposmod(i * 71.0, 320.0), 70.0 + fposmod(i * 37.0, 150.0), 3, 1), Color(0.32, 0.58, 0.3))
	for i in 27:
		draw_rect(Rect2(i * 12, 46, 9, 24), c_dark)
		draw_rect(Rect2(i * 12 + 1, 47, 7, 23), Color(0.86, 0.8, 0.7))
	draw_rect(Rect2(0, 54, W, 2), Color(0.66, 0.6, 0.5))
	for hp: Vector2 in GA_HOLES:
		oval(hp, 9.0, 4.0, Color(0.3, 0.2, 0.12))
		oval(hp + Vector2(0, 1), 7.0, 3.0, c_dark)


func draw_gard() -> void:
	var t := ga_t
	var gt := Time.get_ticks_msec() / 1000.0
	if ga_stage >= 5:
		draw_bedroom()
		return
	if ga_stage == 1:
		draw_garden_bg(false)
		draw_rect(Rect2(26, 22, 268, 180), c_dark)
		draw_rect(Rect2(28, 24, 264, 176), Color(0.1, 0.2, 0.12, 0.97))
		txto("THE GARDEN", 160, 30, c_green, 2, 1, c_dark)
		txt("CLICK A PLANT AND MEPH WATERS IT", 160, 54, c_white, 1, 1)
		txt("WATERED PLANTS GROW. DRY ONES WITHER", 160, 65, c_white, 1, 1)
		txt("LOSE ONE AND THE GARDEN IS LOST", 160, 76, c_yellow, 1, 1)
		squinnie(Vector2(150, 124), 1.0, 3.0, gt, false)
		txt("SQUINNIES WILL COME FOR THE PLANTS", 160, 132, c_white, 1, 1)
		txt("CLICK ONE AND MEPH IMMOLATES IT", 160, 143, c_red, 1, 1)
		txt("GROW ALL SIX TO WIN", 160, 160, c_green, 1, 1)
		if fmod(t, 0.9) < 0.6:
			txts("CLICK TO START", 160, 182, c_yellow, 1, 1)
		return
	if ga_stage == 2 and ga_cs >= 0.0:
		draw_sq_cut()
		return
	var dead := ga_stage == 3
	draw_garden_bg(dead)
	# what is left of the ones he caught
	for f: Dictionary in ga_fx:
		var fp: Vector2 = f["p"]
		oval(fp, 6.0, 2.0, Color(0.16, 0.14, 0.16, clampf(6.0 - float(f["t"]), 0.0, 1.0)))
	if ga_stage == 2:
		for h in 6:
			if float(ga_peek[h]) > 0.0:
				var up := minf(1.0, minf(float(ga_peek[h]), 0.3) / 0.3)
				squinnie(GA_HOLES[h] + Vector2(-5, 6.0 - up * 5.0), 1.0 if GA_HOLES[h].x < 160.0 else -1.0, 1.0, gt, true)
	var items: Array = []
	for i in ga_plants.size():
		items.append([(ga_plants[i]["p"] as Vector2).y, 0, i])
	for i in ga_sq.size():
		items.append([(ga_sq[i]["p"] as Vector2).y + 1.0, 1, i])
	items.append([ga_mp.y, 2, 0])
	if ga_stage == 0:
		items.append([150.0, 3, 0])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for it: Array in items:
		if it[1] == 0:
			ga_plant(ga_plants[it[2]], gt)
		elif it[1] == 1:
			var q: Dictionary = ga_sq[it[2]]
			var qp: Vector2 = q["p"]
			var qd := (ga_plants[int(q["to"])]["p"] as Vector2).x - qp.x
			squinnie(qp + Vector2(0, -roundf(absf(sin(gt * 12.0)) * 2.0) if not q["eat"] else 0.0), -1.0 if q["eat"] else (1.0 if qd > 0.0 else -1.0), 1.0, gt, false)
			if q["eat"] and int(gt * 8.0) % 2 == 0:
				txt("NOM", qp.x, qp.y - 22, c_red, 1, 1)
		elif it[1] == 2:
			var fr := 0
			var watering := false
			if ga_stage == 0:
				if t >= 7.4:
					fr = 6
				else:
					watering = t < 3.4
			elif ga_stage == 2:
				if ga_goal >= 0:
					var to := (ga_plants[ga_goal]["p"] as Vector2) + Vector2(-20, 4) - ga_mp
					if to.length() > 2.0:
						fr = [1, 0, 2, 0][int(gt * 10.0) % 4]
					else:
						watering = true
			elif ga_stage == 3:
				fr = 5
			elif ga_stage == 4:
				fr = 7 if int(gt * 6.0) % 2 == 0 else 0
			var jit := Vector2(roundf(sin(gt * 50.0)), 0) if ga_stage == 0 and t >= 7.4 else Vector2.ZERO
			ga_meph(ga_mp + jit, fr, ga_face, 1.0, watering, gt)
			if ga_stage == 3:
				for i in 2:
					var tph := fposmod(gt * 1.2 + i * 0.5, 1.0)
					draw_rect(Rect2(ga_mp.x - 2 + i * 8, ga_mp.y - 26 + tph * 22.0, 2, 3), Color(0.4, 0.7, 1.0))
		else:
			# the one the camera goes looking for
			if t >= 3.0:
				var chew := Vector2(0, -1) if int(gt * 6.0) % 2 == 0 else Vector2.ZERO
				squinnie(Vector2(250, 152) + chew, -1.0, 1.0, 0.0, false)
	for f: Dictionary in ga_fx:
		var ft := float(f["t"])
		if ft < 0.6:
			var fp2: Vector2 = f["p"]
			fire_column(fp2 + Vector2(0, 2), 16.0, 34.0 * sin(ft / 0.6 * PI), gt)
			flame_row(fp2 + Vector2(0, 3), 22.0, 10.0, gt, 1.0)
	if ga_stage == 0:
		if t >= 0.8 and t < 3.3:
			bubble(["THIS IS GOING TO BE", "A GREAT YEAR", "FOR THE GARDEN."], 110, 84, c_dark)
		elif t >= 7.8:
			bubble(["DAMN SQUINNIES."], 110, 86, c_red)
			for i in 2:
				var sph := fposmod(gt * 1.5 + i * 0.5, 1.0)
				oval(Vector2(100 + i * 22, 92.0 - sph * 10.0), 3.0, 2.0, Color(1, 1, 1, 0.7 * (1.0 - sph)))
	elif ga_stage == 2:
		draw_rect(Rect2(0, 0, W, 12), Color(0.05, 0.12, 0.08, 0.9))
		var dn := 0
		for pl: Dictionary in ga_plants:
			if float(pl["g"]) >= 1.0:
				dn += 1
		txt("GROWN %d/6" % dn, 4, 2, c_green)
		txt("%d SECONDS" % int(ga_time), 316, 2, c_white, 1, 2)
		if ga_time < 5.0:
			txts("CLICK A PLANT TO WATER IT", 160, 22, c_yellow, 1, 1)
		if ga_first == 1 and ga_sq.size() > 0:
			# the first one: slowed right down, with a target on it
			var fq: Vector2 = (ga_sq[0]["p"] as Vector2) + Vector2(0, -4)
			var rr := 12.0 + roundf(absf(sin(gt * 6.0)) * 3.0)
			draw_arc(fq, rr, 0.0, TAU, 24, c_red, 2.0)
			draw_line(fq + Vector2(-rr - 4, 0), fq + Vector2(-rr + 5, 0), c_red, 2.0)
			draw_line(fq + Vector2(rr + 4, 0), fq + Vector2(rr - 5, 0), c_red, 2.0)
			draw_line(fq + Vector2(0, -rr - 4), fq + Vector2(0, -rr + 5), c_red, 2.0)
			draw_line(fq + Vector2(0, rr + 4), fq + Vector2(0, rr - 5), c_red, 2.0)
			draw_rect(Rect2(0, 0, W, H), Color(0.0, 0.0, 0.1, 0.25))
			txto("CLICK THE SQUINNIE!", 160, 28, c_yellow if int(gt * 4.0) % 2 == 0 else c_white, 2, 1, c_dark)
	elif ga_stage == 3:
		draw_rect(Rect2(50, 30, 220, 44), c_dark)
		draw_rect(Rect2(52, 32, 216, 40), Color(0.14, 0.12, 0.2, 0.96))
		txto("THE GARDEN WITHERED", 160, 37, c_blue, 2, 1, c_dark)
		if fmod(t, 0.9) < 0.6 and t > 1.0:
			txts("CLICK TO TRY AGAIN", 160, 58, c_white, 1, 1)
	elif ga_stage == 4:
		txto("A GREAT YEAR", 160, 20, c_yellow, 3, 1, c_dark)
		txto("FOR THE GARDEN!", 160, 46, c_yellow, 2, 1, c_dark)
		sparkles(Vector2(160, 190), 6.0, gt, 40)
	if ga_stage == 0:
		var fo := clampf((t - 9.8) / 0.4, 0.0, 1.0)
		if fo > 0.0:
			draw_rect(Rect2(-200, -200, 800, 700), Color(0, 0, 0, fo))


# A demon in a nightgown. Hers is purple, and she has the hair for it.
func gown_demon(at: Vector2, fr: int, face: float, rot: float, sy: float, she: bool, gt: float) -> void:
	draw_set_transform(at.round(), rot, Vector2(2.0 * face, 2.0 * sy))
	var md := Color(0.85, 0.6, 1.0) if she else Color.WHITE
	if she:
		draw_rect(Rect2(-13, -36, 4, 22), Color(0.16, 0.08, 0.2))
		draw_rect(Rect2(11, -36, 4, 20), Color(0.16, 0.08, 0.2))
	draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(fr * 64, 112, 64, 56), md)
	var silk := Color(0.55, 0.3, 0.9) if she else Color(1.0, 0.55, 0.75)
	draw_rect(Rect2(-8, -15, 18, 9), silk)
	draw_rect(Rect2(-10, -7, 22, 2), silk.lightened(0.3))
	draw_rect(Rect2(-7, -17, 1, 2), silk.lightened(0.3))
	draw_rect(Rect2(8, -17, 1, 2), silk.lightened(0.3))
	for i in 3:
		draw_rect(Rect2(-6 + i * 6, -14 + (i % 2) * 2 + int(gt * 2.0 + i) % 2, 1, 4), silk.lightened(0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Laundry in flight: 0 towel, 1 bra, 2 shirt, 3 undies
func laundry(at: Vector2, rot: float, kind: int) -> void:
	draw_set_transform(at.round(), rot, Vector2(2, 2))
	match kind:
		0:
			draw_rect(Rect2(-8, -5, 16, 10), c_dark)
			draw_rect(Rect2(-7, -4, 14, 8), Color(0.55, 0.8, 1.0))
			draw_rect(Rect2(-7, -2, 14, 1), c_white)
			draw_rect(Rect2(-7, 1, 14, 1), c_white)
		1:
			oval(Vector2(-4, 0), 4.5, 4.0, c_dark)
			oval(Vector2(4, 0), 4.5, 4.0, c_dark)
			oval(Vector2(-4, 0), 3.5, 3.0, Color(1.0, 0.45, 0.7))
			oval(Vector2(4, 0), 3.5, 3.0, Color(1.0, 0.45, 0.7))
			draw_rect(Rect2(-1, -1, 2, 1), Color(1.0, 0.45, 0.7))
			draw_line(Vector2(-7, -2), Vector2(-9, -7), Color(1.0, 0.45, 0.7), 1.0)
			draw_line(Vector2(7, -2), Vector2(9, -7), Color(1.0, 0.45, 0.7), 1.0)
		2:
			draw_rect(Rect2(-9, -6, 18, 5), c_dark)
			draw_rect(Rect2(-6, -6, 12, 13), c_dark)
			draw_rect(Rect2(-8, -5, 16, 3), Color(0.4, 0.85, 0.5))
			draw_rect(Rect2(-5, -5, 10, 11), Color(0.4, 0.85, 0.5))
			draw_rect(Rect2(-2, -5, 4, 2), c_dark)
			draw_rect(Rect2(-3, 0, 6, 1), c_white)
		_:
			draw_rect(Rect2(-7, -5, 14, 10), c_dark)
			draw_rect(Rect2(-6, -4, 12, 8), c_white)
			draw_rect(Rect2(-1, 1, 2, 4), c_dark)
			draw_rect(Rect2(-6, -4, 12, 1), Color(0.9, 0.2, 0.3))
			for i in 4:
				draw_rect(Rect2(-5 + i * 3, -2 + (i % 2) * 2, 2, 2), Color(0.9, 0.2, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func pillow(at: Vector2, rot: float) -> void:
	draw_set_transform(at.round(), rot, Vector2.ONE)
	draw_rect(Rect2(-15, -10, 30, 20), c_dark)
	draw_rect(Rect2(-14, -9, 28, 18), c_white)
	draw_rect(Rect2(-14, 5, 28, 4), Color(0.82, 0.86, 0.95))
	draw_rect(Rect2(-10, -6, 6, 2), Color(0.82, 0.86, 0.95))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_bedroom() -> void:
	var t := ga_t
	var gt := Time.get_ticks_msec() / 1000.0
	draw_rect(Rect2(0, 0, W, H), Color(0.2, 0.1, 0.24))
	for i in 11:
		draw_rect(Rect2(i * 32, 0, 1, 150), Color(0.26, 0.14, 0.3))
	draw_rect(Rect2(0, 150, W, 74), Color(0.36, 0.2, 0.16))
	# window, moon
	draw_rect(Rect2(28, 30, 54, 50), c_dark)
	draw_rect(Rect2(30, 32, 50, 46), Color(0.08, 0.1, 0.3))
	oval(Vector2(62, 48), 9.0, 9.0, Color(0.95, 0.95, 0.8))
	draw_rect(Rect2(54, 32, 2, 46), c_dark)
	# the door she comes in by
	draw_rect(Rect2(262, 60, 40, 92), c_dark)
	draw_rect(Rect2(264, 62, 36, 90), Color(0.45, 0.28, 0.2) if not (ga_stage == 5 and t >= 3.0) else Color(0.9, 0.8, 0.5))
	# lava lamp and candles
	draw_rect(Rect2(232, 118, 10, 30), Color(0.5, 0.1, 0.5))
	oval(Vector2(237, 138.0 - fposmod(gt * 6.0, 16.0)), 3.0, 4.0, Color(1.0, 0.4, 0.8))
	# the bed
	draw_rect(Rect2(56, 96, 8, 92), Color(0.3, 0.14, 0.12))
	draw_rect(Rect2(56, 96, 176, 34), c_dark)
	draw_rect(Rect2(58, 98, 172, 32), Color(0.5, 0.16, 0.2))
	draw_rect(Rect2(54, 152, 200, 40), c_dark)
	draw_rect(Rect2(56, 154, 196, 22), Color(0.96, 0.9, 0.94))
	draw_rect(Rect2(56, 172, 196, 18), Color(0.8, 0.25, 0.4))
	draw_gore_layer()
	var mp := Vector2(122, 168)
	var sp := Vector2(204, 168)
	if ga_stage == 5:
		# very comfortable
		if t < 5.2:
			gown_demon(Vector2(150, 150), 0, 1.0, -PI / 2.0, 1.0 + sin(gt * 2.0) * 0.03, false, gt)
			pillow(Vector2(92, 146), 0.0)
			if t >= 0.6 and t < 3.0:
				bubble(["AHH. A GOOD DAY'S", "GARDENING."], 130, 108, c_dark)
		else:
			gown_demon(mp, 7 if int(gt * 6.0) % 2 == 0 else 0, 1.0, 0.0, 1.0, false, gt)
			pillow(mp + Vector2(26, -50), 0.3)
		if t >= 3.0:
			var sx := lerpf(300.0, sp.x, clampf((t - 3.0) / 1.2, 0.0, 1.0))
			var sy0 := lerpf(152.0, sp.y, clampf((t - 3.6) / 0.6, 0.0, 1.0))
			gown_demon(Vector2(sx, sy0), [1, 0, 2, 0][int(gt * 10.0) % 4] if t < 4.2 else 0, -1.0, 0.0, 1.0, true, gt)
			pillow(Vector2(sx - 28, sy0 - 46), -0.3)
			if t >= 4.0:
				bubble(["PILLOW FIGHT?"], 214, 96, Color(0.5, 0.2, 0.8))
		if t >= 5.4:
			bubble(["OH, IT IS ON."], 110, 92, c_red)
	elif ga_stage == 6:
		var sw := sin(ga_sw * PI * 0.5 + gt * (1.0 + ga_pt * 0.25))
		var hop := absf(sw) * (2.0 + minf(10.0, ga_pt * 0.4))
		gown_demon(mp + Vector2(0, -hop), 4 if sw > 0.0 else 7, 1.0, 0.0, 1.0, false, gt)
		gown_demon(sp + Vector2(0, -(2.0 + minf(10.0, ga_pt * 0.4)) + hop), 7 if sw > 0.0 else 4, -1.0, 0.0, 1.0, true, gt)
		pillow(Vector2(lerpf(150.0, 190.0, sw * 0.5 + 0.5), 112.0 - hop), sw * 1.2)
		pillow(Vector2(lerpf(176.0, 136.0, sw * 0.5 + 0.5), 124.0 + hop * 0.5), -sw * 1.2 + 0.4)
		if absf(sw) > 0.85:
			txto(["WHUMP", "POOF", "THWAP", "FWUMP"][int(ga_sw) % 4], 163, 84 - int(ga_sw) % 3 * 6, c_white, 1, 1, c_dark)
	else:
		# 7 and 8: how it ends
		var flop := clampf(t / 0.6, 0.0, 1.0) if ga_stage == 7 else 1.0
		var breathe := 1.0 + sin(gt * 1.6) * 0.05
		if ga_big and ga_stage == 7 and t < 1.6:
			gown_demon(mp + Vector2(roundf(sin(gt * 70.0) * 3.0), -8), 7, 1.0, 0.0, 1.0, false, gt)
			gown_demon(sp + Vector2(roundf(cos(gt * 70.0) * 3.0), -8), 7, -1.0, 0.0, 1.0, true, gt)
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 1.0, 1.0, 0.5 * (1.0 - fposmod(t / 0.2, 1.0))))
		else:
			gown_demon(Vector2(130, 150), 0, 1.0, -PI / 2.0 * flop, breathe, false, gt)
			gown_demon(Vector2(190, 150), 0, -1.0, PI / 2.0 * flop, 2.0 - breathe, true, gt)
			pillow(Vector2(70, 146), 0.0)
			pillow(Vector2(244, 146), 0.0)
			if not ga_big or t > 3.2 or ga_stage == 8:
				for i in 3:
					var zp := fposmod(gt * 0.5 + i * 0.33, 1.0)
					txt("Z", 150.0 + i * 8.0 + zp * 10.0, 120.0 - zp * 40.0 - i * 4.0, Color(1, 1, 1, 1.0 - zp), 1 + (i % 2), 1)
		if ga_stage == 7:
			if ga_big:
				if t > 1.2:
					txto("ULTIMATE SATISFACTION", 160, 28, c_red, 2, 1, c_dark)
					txto("ACHIEVED", 160, 48, c_yellow if int(gt * 5.0) % 2 == 0 else c_white, 3, 1, c_dark)
			elif t > 0.8:
				txto("WORN OUT.", 160, 34, c_grey, 2, 1, c_dark)
				txt("THEY LIE BACK, BREATHE DEEP, AND SLEEP", 160, 56, c_white, 1, 1)
	for cl: Dictionary in ga_cl:
		var clp: Vector2 = cl["p"]
		laundry(clp, float(cl["r"]), int(cl["k"]))
		if float(cl["t"]) < 0.9:
			var nm: String = ["TOWEL!", "BRA!", "SHIRT!", "UNDIES!"][int(cl["k"])]
			txto(nm, clampf(clp.x, 30.0, 290.0), maxf(44.0, clp.y - 22.0), c_yellow, 1, 1, c_dark)
	for fe: Dictionary in ga_fe:
		var fp: Vector2 = fe["p"]
		draw_rect(Rect2(roundf(fp.x), roundf(fp.y), 3, 1), c_white)
		draw_rect(Rect2(roundf(fp.x) + 1, roundf(fp.y) - 1, 1, 3), Color(0.86, 0.9, 1.0))
	if ga_stage == 6:
		draw_rect(Rect2(0, 0, W, 40), Color(0.08, 0.04, 0.12, 0.9))
		var need := 1.0 + 0.165 * ga_pt
		if ga_taps == 0:
			txto("PILLOW FIGHT!", 160, 4, Color(1.0, 0.5, 0.8), 2, 1, c_dark)
			txt("TAP SPACE - SLOWLY AT FIRST", 160, 26, c_white if fmod(t, 0.6) < 0.4 else c_yellow, 1, 1)
		else:
			txto("KEEP IT UP!" if need < 4.0 else ("FASTER!" if need < 6.5 else "FASTER!!!"), 160, 3, c_yellow if need < 4.0 else c_red, 2, 1, c_dark)
			draw_rect(Rect2(104, 23, 150, 11), c_dark)
			draw_rect(Rect2(105, 24, roundf(148.0 * clampf(ga_e, 0.0, 1.0)), 9), Color(1.0, 0.5, 0.8) if ga_e > 0.3 else c_red)
			txt("SCORE %d" % ga_score(), 316, 25, c_white, 1, 2)
			txt("NEED %.1f TAPS/S" % need, 4, 25, Color(0.6, 0.9, 1.0))
	elif ga_stage == 8:
		draw_rect(Rect2(60, 22, 200, 78), c_dark)
		draw_rect(Rect2(62, 24, 196, 74), Color(0.14, 0.05, 0.2, 0.96))
		txto("WHAT A NIGHT" if ga_big else "A QUIET NIGHT", 160, 28, c_yellow, 2, 1, c_dark)
		txt("SCORE", 80, 50, c_white)
		txt("%d" % ga_score(), 240, 50, c_white, 1, 2)
		txt("BEST", 80, 62, c_white)
		txt("%d" % int(stats.get("hi_pillow", 0)), 240, 62, c_yellow, 1, 2)
		txt("LASTED %.1f SECONDS" % ga_pt, 160, 74, c_grey, 1, 1)
		if fmod(t, 0.9) < 0.6 and t > 0.8:
			txts("CLICK TO CONTINUE", 160, 86, c_white, 1, 1)


# ------------------------------------------------------------------ Ctrl+H P: a night out, then jazzercise
# stages: 0 the club, 1 rules card, 2 the class, 3 result
const JZ_LV := ["WARM UP", "FEEL THE BURN", "HIGH KICKS", "MAXIMUM SPANDEX", "TRANSCENDENCE"]


func start_jazz(stage: int) -> void:
	screen = SC_JAZZ
	meph_on = true
	armed = false
	cparts.clear()
	cstains.clear()
	ddp_bodies.clear()
	music.stop()
	jz_set(stage)


func jz_exit() -> void:
	jz_music.stop()
	screen = SC_TITLE
	scr_t = 0.0
	if not muted:
		music.play()


func jz_song(pitch: float) -> void:
	jz_music.pitch_scale = pitch
	jz_last_pos = -1.0
	if not muted:
		jz_music.play()


func jz_set(stage: int) -> void:
	jz_stage = stage
	jz_t = 0.0
	if stage == 0:
		jz_d.clear()
		for i in 14:
			var a := i * TAU / 14.0
			var r := 30.0 + (i % 3) * 15.0
			jz_d.append({"a": a, "r": r, "p": Vector2.ZERO, "cls": PERSON + i % 4, "pal": i % 2, "dead": false})
		jz_kills = 0
		jz_song(0.8)
	elif stage == 1:
		jz_music.stop()
		cparts.clear()
		cstains.clear()
	elif stage == 2:
		jz_beat = 0.0
		jz_miss = 0
		jz_score = 0
		jz_streak = 0
		jz_best = 0
		jz_fb_t = 9.0
		jz_notes.clear()
		for b in range(4, 232):
			if b >= 36 or b % 2 == 0:
				jz_notes.append([float(b), 0])
			if b >= 100 and b % (8 if b < 164 else 4) == (6 if b < 164 else 2):
				jz_notes.append([b + 0.5, 0])
		jz_song(1.0)
	elif stage == 3:
		jz_music.stop()
		sfx("win" if jz_won else "lose")
	elif stage == 4:
		# thrown out
		jz_music.stop()
		jz_rk = 0
		cparts.clear()
		cstains.clear()
		sfx("lose")


func jz_pitch() -> float:
	return minf(2.0, 1.0 + jz_beat * 0.005)


func jz_lv() -> int:
	return clampi(int(jz_beat / 50.0), 0, 4)


# how far either side of a note still counts, in beats (about an eighth of a second)
func jz_win() -> float:
	return clampf(0.125 * 2.0 * jz_pitch(), 0.22, 0.45)


func jz_missed(why: String) -> void:
	jz_miss += 1
	jz_streak = 0
	jz_fb = why
	jz_fb_t = 0.0
	sfx("splat")
	shake_t = 0.12
	shake_amp = 2.0


func jz_press() -> void:
	var best := -1
	var bd := 99.0
	for i in jz_notes.size():
		if int(jz_notes[i][1]) == 0:
			var d := absf(float(jz_notes[i][0]) - jz_beat)
			if d < bd:
				bd = d
				best = i
	if best < 0 or bd > jz_win():
		jz_missed("OFF THE BEAT")
		return
	jz_notes[best][1] = 1
	var perfect := bd < jz_win() * 0.45
	jz_streak += 1
	jz_best = maxi(jz_best, jz_streak)
	jz_score += (100 if perfect else 50) * (1 + jz_streak / 10)
	jz_fb = "PERFECT!" if perfect else "GOOD"
	jz_fb_t = 0.0


func jz_key(key: int) -> void:
	if key == KEY_ESCAPE:
		jz_exit()
	elif key == KEY_SPACE and jz_stage == 2:
		jz_press()
	elif key == KEY_SPACE or key == KEY_ENTER:
		jz_click()


func jz_click() -> void:
	if jz_stage == 0 and jz_t > 0.5:
		if jz_kills < 14:
			tally("club", 14 - jz_kills)
			tally("meph", 14 - jz_kills)
		jz_set(1)
	elif jz_stage == 1 and jz_t > 0.4:
		jz_set(2)
	elif jz_stage == 3 and jz_t > 1.0:
		jz_exit()
	elif jz_stage == 4 and jz_t > 0.5:
		jz_rage_end()


func jz_update(dt: float) -> void:
	var was := jz_t
	jz_t += dt
	jz_fb_t += dt
	gore_step(dt)
	if jz_stage == 0:
		# drawn in close around him
		var pull := 1.0 - 0.4 * clampf(jz_t / 4.0, 0.0, 1.0)
		for d: Dictionary in jz_d:
			if not d["dead"]:
				var a := float(d["a"]) + sin(jz_t * 0.7 + float(d["r"])) * 0.15
				d["p"] = Vector2(160.0 + cos(a) * float(d["r"]) * 1.6 * pull, 152.0 + sin(a) * float(d["r"]) * 0.5 * pull)
		if was < 10.5 and jz_t >= 10.5:
			jz_music.stop()
			sfx("shing")
			sfx("demon")
		while jz_kills < 14 and jz_t >= 10.8 + jz_kills * 0.2:
			var v: Dictionary = jz_d[jz_kills]
			v["dead"] = true
			jz_kills += 1
			tally("club")
			tally("meph")
			sfx("slash")
			shake_t = 0.15
			shake_amp = 3.0
			blood_burst((v["p"] as Vector2) + Vector2(0, -10), 60, false)
		if was < 14.0 and jz_t >= 14.0:
			sfx("win")
		if jz_t >= 18.4:
			jz_set(1)
	elif jz_stage == 4:
		jz_rage_update(was)
	elif jz_stage == 2:
		var pitch := jz_pitch()
		jz_music.pitch_scale = pitch
		jz_beat += dt * 2.0 * pitch
		if jz_music.playing and not autoplay:
			# keep the notes in step with what is actually coming out of the speakers
			var pos := jz_music.get_playback_position()
			if pos != jz_last_pos:
				jz_last_pos = pos
				var ab := (pos + AudioServer.get_time_since_last_mix() * pitch) * 2.0
				var err := fposmod(ab - jz_beat + 16.0, 32.0) - 16.0
				if absf(err) < 1.0:
					jz_beat += err * 0.1
		var win := jz_win()
		for n: Array in jz_notes:
			if int(n[1]) == 0:
				if jz_beat > float(n[0]) + win:
					n[1] = 2
					jz_missed("MISSED")
				elif autoplay and absf(float(n[0]) - jz_beat) < 0.07:
					jz_press()
		if jz_miss >= 5:
			jz_won = false
			jz_set(4)
		elif jz_beat >= 236.0:
			jz_won = true
			jz_set(3)


func jz_rage_tally(n: int) -> void:
	tally("jazz", n)
	tally("meph", n)
	jz_rk += n


# the two in the class, then everyone at head office
func jz_rage_end() -> void:
	if jz_rk < 26:
		jz_rage_tally(26 - jz_rk)
	cparts.clear()
	cstains.clear()
	if not jz_music.playing:
		jz_song(1.0)
	jz_stage = 3
	jz_t = 0.0


func jz_rage_update(was: float) -> void:
	var t := jz_t
	if was < 1.2 and t >= 1.2:
		sfx("shing")
		sfx("demon")
	if was < 2.0 and t >= 2.0:
		sfx("slash")
		blood_burst(Vector2(78, 160), 140, false)
		jz_rage_tally(1)
	if was < 2.5 and t >= 2.5:
		sfx("slash")
		blood_burst(Vector2(244, 160), 140, false)
		jz_rage_tally(1)
	if t >= 2.0 and t < 4.4:
		shake_t = maxf(shake_t, 0.1)
		shake_amp = 3.0
		if int(was / 0.3) != int(t / 0.3):
			sfx("slash")
			blood_burst(Vector2(randf_range(30, 290), randf_range(60, 180)), 70, false)
	if was < 3.2 and t >= 3.2:
		sfx("meph")
	if was < 4.5 and t >= 4.5:
		cparts.clear()
		cstains.clear()
	if was < 7.8 and t >= 7.8:
		sfx("fire")
		sfx("rumble")
		shake_t = 1.2
		shake_amp = 4.0
		jz_rage_tally(24)
	if was < 8.7 and t >= 8.7:
		sfx("fire")
	if was < 9.3 and t >= 9.3:
		sfx("laugh")
	if was < 10.0 and t >= 10.0:
		jz_song(1.0)
	if t >= 17.0:
		jz_rage_end()


func draw_park(gt: float, ph: float) -> void:
	draw_rect(Rect2(0, 0, W, 60), Color(0.98, 0.62, 0.42))
	draw_rect(Rect2(0, 60, W, 40), Color(1.0, 0.76, 0.5))
	draw_rect(Rect2(0, 100, W, 34), Color(1.0, 0.86, 0.62))
	oval(Vector2(248, 96), 24.0, 24.0, Color(1.0, 0.95, 0.6))
	oval(Vector2(70, 150), 120.0, 40.0, Color(0.3, 0.5, 0.36))
	oval(Vector2(260, 156), 130.0, 38.0, Color(0.26, 0.46, 0.34))
	draw_rect(Rect2(0, 134, W, 90), Color(0.42, 0.68, 0.4))
	for i in 30:
		draw_rect(Rect2(fposmod(i * 71.0, 320.0), 140.0 + fposmod(i * 37.0, 80.0), 3, 1), Color(0.34, 0.58, 0.34))
	oval(Vector2(256, 186), 44.0, 12.0, Color(0.3, 0.55, 0.85))
	oval(Vector2(250, 184), 20.0, 4.0, Color(0.55, 0.78, 0.98))
	for tp: Vector2 in [Vector2(20, 150), Vector2(52, 142), Vector2(96, 146), Vector2(204, 142), Vector2(300, 150), Vector2(286, 142)]:
		ddp_tree(tp)
	# a bench with nobody on it
	draw_rect(Rect2(44, 172, 34, 3), Color(0.5, 0.32, 0.2))
	draw_rect(Rect2(44, 164, 34, 3), Color(0.5, 0.32, 0.2))
	draw_rect(Rect2(46, 164, 2, 16), c_dark)
	draw_rect(Rect2(74, 164, 2, 16), c_dark)
	for i in 3:
		# birds, keeping their distance
		var bp := Vector2(fposmod(gt * (9.0 + i * 3.0) + i * 110.0, 360.0) - 20.0, 30.0 + i * 14.0 + sin(gt * 2.0 + i) * 3.0)
		var fl := 1.0 if int(gt * 5.0 + i) % 2 == 0 else -1.0
		draw_line(bp, bp + Vector2(-4, -3 * fl), c_dark, 1.0)
		draw_line(bp, bp + Vector2(4, -3 * fl), c_dark, 1.0)
	# his own tape deck
	var pulse := 1.0 - fposmod(ph, 1.0)
	draw_rect(Rect2(104, 184, 26, 14), c_dark)
	draw_rect(Rect2(105, 185, 24, 12), Color(0.3, 0.3, 0.36))
	for sd in 2:
		oval(Vector2(111 + sd * 12, 191), 3.0 + pulse * 1.5, 3.0 + pulse * 1.5, c_dark)
	for i in 3:
		var nph := fposmod(gt * 0.5 + i * 0.33, 1.0)
		var np2 := Vector2(112.0 + i * 6.0 + sin(gt * 3.0 + i) * 3.0, 180.0 - nph * 34.0)
		draw_rect(Rect2(np2.x, np2.y, 2, 6), Color(c_dark, 1.0 - nph))
		draw_rect(Rect2(np2.x - 2, np2.y + 5, 3, 2), Color(c_dark, 1.0 - nph))
	jz_meph(Vector2(170, 204), ph, 1, gt)
	for i in 4:
		var hph := fposmod(gt * 0.4 + i * 0.25, 1.0)
		tiny_heart(Vector2(150.0 + i * 14.0, 130.0 - hph * 36.0), Color(1.0, 0.4, 0.6, 1.0 - hph))


func draw_jz_rage() -> void:
	var t := jz_t
	var gt := Time.get_ticks_msec() / 1000.0
	var cap := ""
	if t < 4.5:
		# 1. the class has an opinion, and then it does not
		draw_studio(0.0, 0, gt)
		for sd in 2:
			var dp := Vector2(78, 190) if sd == 0 else Vector2(244, 190)
			if t < (2.0 if sd == 0 else 2.5):
				var shiver := 0.0 if t < 1.2 else gt * 9.0
				if sd == 0:
					spandex(dp, Color(1.0, 0.3, 0.7), Color(1.0, 0.9, 0.2), Color(1.0, 0.85, 0.3), true, shiver, 0, 1.0)
				else:
					spandex(dp, Color(0.2, 0.7, 1.0), Color(0.6, 1.0, 0.3), Color(0.35, 0.2, 0.1), false, shiver, 0, -1.0)
			else:
				oval(dp + Vector2(0, 2), 30.0, 7.0, Color(0.35, 0.02, 0.05))
				oval(dp + Vector2(0, 2), 22.0, 4.0, Color(0.6, 0.03, 0.07))
				draw_rect(Rect2(dp.x - 12, dp.y - 3, 10, 4), Color(1.0, 0.3, 0.7) if sd == 0 else Color(0.2, 0.7, 1.0))
				draw_rect(Rect2(dp.x + 6, dp.y - 1, 8, 3), Color(1.0, 0.9, 0.2) if sd == 0 else Color(0.6, 1.0, 0.3))
		draw_gore_layer()
		var mp := Vector2(160, 196)
		if t < 1.2:
			ddp_meph(mp, 0, 1, 2.0, false, gt, false)
			bubble(["YOU ARE OFF THE BEAT.", "OUT OF MY CLASS."], 92, 122, c_dark)
		elif t < 2.0:
			ddp_meph(mp + Vector2(roundf(sin(gt * 60.0) * 2.0), 0), 6, 1, 2.0, false, gt, false)
			draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, 0.3 * (t - 1.2) / 0.8))
			txto("...", 160, 96, c_red, 4, 1, c_dark)
		else:
			var ki := int((t - 2.0) / 0.25)
			var kx: float = [104.0, 218.0, 60.0, 262.0, 160.0, 120.0, 204.0, 40.0, 282.0, 160.0][ki % 10]
			ddp_meph(Vector2(kx, 196), 4 if int(t * 16.0) % 2 == 0 else 3, 1 if ki % 2 == 1 else -1, 2.0, true, gt, false)
			draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, 0.22 * (1.0 - fposmod((t - 2.0) / 0.25, 1.0))))
			if int(t * 6.0) % 2 == 0:
				txto("NOBODY THROWS MEPH OUT", 160, 60, c_red, 2, 1, c_dark)
	elif t < 10.0:
		# 2. outside, and across the road
		var u := t - 4.5
		draw_rect(Rect2(0, 0, W, 90), Color(0.24, 0.2, 0.42))
		draw_rect(Rect2(0, 90, W, 50), Color(0.5, 0.3, 0.45))
		draw_rect(Rect2(0, 140, W, 32), Color(0.85, 0.5, 0.4))
		for i in 14:
			var bh := 20.0 + fposmod(i * 37.0, 34.0)
			draw_rect(Rect2(i * 24 - 4, 172 - bh, 20, bh), Color(0.16, 0.13, 0.28))
		draw_rect(Rect2(0, 172, W, 6), Color(0.6, 0.6, 0.66))
		draw_rect(Rect2(0, 178, W, 46), Color(0.2, 0.2, 0.26))
		for i in 8:
			draw_rect(Rect2(i * 44 + 6, 198, 22, 2), Color(0.9, 0.85, 0.4))
		# the studio he has just left
		draw_rect(Rect2(12, 116, 88, 56), c_dark)
		draw_rect(Rect2(14, 118, 84, 54), Color(0.95, 0.7, 0.8))
		draw_rect(Rect2(14, 118, 84, 10), Color(1.0, 0.3, 0.7))
		txt("JAZZERCISE", 56, 120, c_white, 1, 1)
		draw_rect(Rect2(52, 144, 16, 28), c_dark)
		for sd in 2:
			draw_rect(Rect2(20 + sd * 54, 136, 22, 18), Color(0.78, 0.9, 0.98))
			draw_rect(Rect2(22 + sd * 54, 138, 12, 14), Color(0.7, 0.04, 0.08))
			draw_rect(Rect2(26 + sd * 54, 150, 3, 8), Color(0.7, 0.04, 0.08))
		# head office
		var burn := clampf((u - 3.3) / 1.7, 0.0, 1.0)
		var tw := Color(0.86, 0.36, 0.62).lerp(Color(0.12, 0.08, 0.1), clampf((u - 4.2) / 1.2, 0.0, 1.0))
		draw_rect(Rect2(212, 10, 88, 162), c_dark)
		draw_rect(Rect2(214, 12, 84, 160), tw)
		for r in 11:
			for c in 5:
				var lit := burn * 13.0 - (10 - r)
				var wc := Color(0.7, 0.88, 1.0)
				if lit > 2.5:
					wc = Color(0.08, 0.05, 0.06)
				elif lit > 0.0:
					wc = Color(1.0, 0.75, 0.2) if int(gt * 12.0 + r + c) % 2 == 0 else Color(1.0, 0.4, 0.1)
				draw_rect(Rect2(220 + c * 15, 42 + r * 11, 11, 7), wc)
		draw_rect(Rect2(218, 15, 76, 22), c_white if burn < 0.8 else Color(0.3, 0.26, 0.26))
		txt("JAZZERCISE", 256, 17, Color(1.0, 0.3, 0.7), 1, 1)
		txt("WORLD HQ", 256, 27, c_dark, 1, 1)
		draw_rect(Rect2(246, 150, 20, 22), c_dark)
		var mp2 := Vector2(62, 176)
		var mfr := 0
		if u >= 2.0 and u < 3.1:
			mp2.x = lerpf(62.0, 176.0, (u - 2.0) / 1.1)
			mfr = [1, 0, 2, 0][int(u * 10.0) % 4]
		elif u >= 3.1:
			mp2.x = 176.0
			mfr = 4 if u < 4.9 else (7 if int(u * 6.0) % 2 == 0 else 0)
		ddp_meph(mp2, mfr, 1, 1.0, true, gt, false)
		if u >= 3.1 and u < 4.9:
			# everything he has, straight at the front door
			for i in 16:
				var su := fposmod(gt * 2.5 + i / 16.0, 1.0)
				var sp := Vector2(lerpf(mp2.x + 20.0, 256.0, su), lerpf(mp2.y - 24.0, 130.0 - i * 5.0, su)) + Vector2(sin(gt * 30.0 + i) * 2.0, cos(gt * 26.0 + i) * 2.0)
				oval(sp, 3.0 + su * 5.0, 3.0 + su * 4.0, Color(1.0, 0.5, 0.1) if i % 2 == 0 else Color(1.0, 0.9, 0.3))
		if burn > 0.0:
			var up := clampf((u - 3.3) / 0.9, 0.0, 1.0)
			fire_column(Vector2(256, 174), 84.0, 200.0 * up, gt)
			flame_row(Vector2(256, 176), 120.0 * up, 34.0, gt * 1.3, 3.0)
			for i in 9:
				var sm := fposmod(gt * 0.3 + i * 0.11, 1.0)
				oval(Vector2(256.0 + sin(i * 2.4) * 30.0 + sm * 24.0, 40.0 - sm * 60.0), 10.0 + sm * 16.0, 8.0 + sm * 12.0, Color(0.16, 0.14, 0.18, 0.55 * (1.0 - sm) * up))
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.5, 0.1, 0.1 * up))
		if u >= 1.6 and u < 3.3:
			cap = "ACROSS THE ROAD: HEAD OFFICE."
		elif u >= 3.3:
			cap = "NOT ANY MORE."
	else:
		# 3. somewhere nobody can count him in
		draw_park(gt, (t - 10.0) * 2.0)
		cap = "A SECLUDED PARK. JUST HIM AND THE TAPE."
		if t >= 13.4:
			cap = "5, 6, 7, 8..."
	for cut: float in [4.5, 10.0]:
		var ca := 1.0 - absf(t - cut) / 0.3
		if ca > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, ca))
	if cap != "":
		draw_rect(Rect2(0, H - 16, W, 16), Color.BLACK)
		txt(cap, 160, H - 12, c_grey, 1, 1)


func bubble(lines: Array, x: float, y: float, col: Color) -> void:
	var w := 0
	for l: String in lines:
		w = maxi(w, l.length() * 6 + 9)
	var h := lines.size() * 9 + 6
	var bx := clampf(x - w / 2.0, 2.0, W - w - 2.0)
	draw_rect(Rect2(bx - 1, y - h - 1, w + 2, h + 2), c_dark)
	draw_rect(Rect2(bx, y - h, w, h), c_white)
	draw_rect(Rect2(x - 2, y, 5, 3), c_dark)
	draw_rect(Rect2(x - 1, y - 1, 3, 3), c_white)
	for i in lines.size():
		txt(lines[i], bx + w / 2.0, y - h + 4 + i * 9, col, 1, 1)


func tiny_heart(hp: Vector2, col: Color) -> void:
	draw_rect(Rect2(hp.x - 2, hp.y - 1, 2, 2), col)
	draw_rect(Rect2(hp.x + 1, hp.y - 1, 2, 2), col)
	draw_rect(Rect2(hp.x - 1, hp.y + 1, 3, 1), col)
	draw_rect(Rect2(hp.x, hp.y + 2, 1, 1), col)


func draw_club() -> void:
	var t := jz_t
	var gt := Time.get_ticks_msec() / 1000.0
	var killing := t >= 10.5 and t < 13.8
	var after := t >= 13.8
	var cb := t * 1.6 if t < 10.5 else 0.0
	draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.03, 0.14))
	# back wall, bar, sign
	draw_rect(Rect2(0, 60, W, 46), Color(0.13, 0.05, 0.2))
	draw_rect(Rect2(20, 84, 90, 22), Color(0.3, 0.14, 0.2))
	draw_rect(Rect2(20, 84, 90, 3), Color(0.6, 0.3, 0.3))
	for i in 7:
		draw_rect(Rect2(28 + i * 12, 74, 4, 10), [Color(0.3, 0.9, 0.5), Color(0.9, 0.7, 0.2), Color(0.4, 0.6, 1.0)][i % 3])
	txto("CLUB INFERNO", 160, 34, Color(1.0, 0.3, 0.8) if int(gt * 3.0) % 4 != 0 or killing else Color(0.5, 0.15, 0.4), 2, 1, c_dark)
	# the lit floor
	for gy in 6:
		for gx in 16:
			var tc: Color = [Color(1.0, 0.2, 0.6), Color(0.2, 0.8, 1.0), Color(1.0, 0.9, 0.2), Color(0.5, 0.3, 1.0)][(gx + gy * 3 + int(cb)) % 4]
			if killing or after:
				tc = Color(0.6, 0.05, 0.1)
			draw_rect(Rect2(gx * 20, 106 + gy * 17, 19, 16), tc.darkened(0.55 if (gx + gy) % 2 == 0 else 0.7))
	# the ball and its beams
	if not killing:
		for i in 4:
			var bx := 160.0 + sin(gt * (0.7 + i * 0.2) + i * 1.9) * 140.0
			var bc: Color = [Color(1.0, 0.2, 0.6, 0.13), Color(0.2, 0.8, 1.0, 0.13), Color(1.0, 0.9, 0.2, 0.13), Color(0.5, 0.3, 1.0, 0.13)][i]
			draw_colored_polygon(PackedVector2Array([Vector2(160, 20), Vector2(bx - 26, 206), Vector2(bx + 26, 206)]), bc)
	draw_rect(Rect2(159, 0, 2, 12), c_grey)
	oval(Vector2(160, 20), 10.0, 10.0, Color(0.8, 0.82, 0.9))
	for i in 9:
		draw_rect(Rect2(153 + (i % 3) * 5 + int(gt * 4.0) % 2, 14 + (i / 3) * 5, 2, 2), c_white if (i + int(gt * 6.0)) % 3 == 0 else Color(0.55, 0.6, 0.75))
	# the fallen, and what came out of them
	for d: Dictionary in jz_d:
		if d["dead"]:
			var dp: Vector2 = d["p"]
			spr(int(d["cls"]), int(d["pal"]), 8, dp.x, dp.y, 1)
	draw_gore_layer()
	# who is still standing, back to front
	var mp := Vector2(160, 154)
	var mfr := 7 if int(cb * 2.0) % 2 == 0 else 0
	var mface := 1 if int(cb / 2.0) % 2 == 0 else -1
	var m_armed := false
	var guy := Vector2(lerpf(330.0, 190.0, clampf((t - 4.5) / 1.1, 0.0, 1.0)), 156.0)
	if t >= 8.0 and t < 10.5:
		# a long look round the room
		mfr = 0
		mface = 1 if int((t - 8.0) / 0.62) % 2 == 1 else -1
	elif killing:
		m_armed = true
		var ki := clampi(int((t - 10.8) / 0.2), 0, 13)
		if t >= 10.8:
			var vp: Vector2 = jz_d[ki]["p"]
			mp = vp + Vector2(-14 if ki % 2 == 0 else 14, 0)
			mface = 1 if ki % 2 == 0 else -1
			mfr = 4 if int(t * 20.0) % 2 == 0 else 3
		else:
			mfr = 6
	elif after:
		mp = Vector2(160, 154.0 - roundf(absf(sin(t * 9.0)) * 5.0))
		mfr = 7
		mface = 1
	var items: Array = []
	for i in jz_d.size():
		if not jz_d[i]["dead"]:
			items.append([(jz_d[i]["p"] as Vector2).y, i])
	items.append([guy.y, 100])
	items.append([mp.y + 1.0, 101])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for it: Array in items:
		var id: int = it[1]
		if id < 100:
			var d2: Dictionary = jz_d[id]
			var dp2: Vector2 = d2["p"]
			var scared := t >= 10.5
			var fr2 := 5 if scared else (7 if int(cb * 2.0 + id * 0.5) % 2 == 0 else 0)
			spr(int(d2["cls"]), int(d2["pal"]), fr2, dp2.x + roundf(sin(cb * PI + id)), dp2.y - roundf(absf(sin(cb * PI + id * 0.8)) * 2.0), 1 if dp2.x < mp.x else -1)
		elif id == 100:
			if t >= 4.5:
				var gfr := 0
				if t < 5.6:
					gfr = [1, 0, 2, 0][int(t * 10.0) % 4]
				elif after and t >= 15.6:
					gfr = 7 if int(t * 6.0) % 2 == 0 else 0
				spr(PERSON + 1, 0, gfr, guy.x, guy.y, -1)
				draw_rect(Rect2(guy.x - 4, guy.y - 25, 8, 2), Color(0.2, 1.0, 0.9))
		else:
			ddp_meph(mp, mfr, mface, 1.0, m_armed, gt, false)
	if t < 10.5:
		for i in 7:
			# he is having the time of his life
			var ph := fposmod(t * 0.4 + i * 0.143, 1.0)
			tiny_heart(Vector2(128.0 + i * 11.0 + sin(t * 2.0 + i) * 4.0, 128.0 - ph * 46.0), Color(1.0, 0.4, 0.6, 1.0 - ph))
	if after:
		sparkles(mp, 1.0, gt, 20)
		for i in 5:
			var ph2 := fposmod(t * 0.7 + i * 0.2, 1.0)
			tiny_heart(Vector2(140.0 + i * 10.0, 124.0 - ph2 * 40.0), Color(1.0, 0.4, 0.6, 1.0 - ph2))
	# who says what
	if t >= 5.8 and t < 8.4:
		bubble(["HEY! WANT TO COME TO MY", "JAZZERCISE CLASS?"], guy.x, guy.y - 32, c_dark)
	elif t >= 8.4 and t < 10.5:
		bubble(["..."], mp.x, mp.y - 54, c_dark)
	elif t >= 14.2:
		bubble(["I WOULD LOVE TO GO", "TO JAZZERCISE!!!"], mp.x - 24, mp.y - 56, c_red)
		if t >= 16.2:
			bubble(["GREAT! BRING A TOWEL."], guy.x + 30, guy.y - 32, c_dark)
	if killing:
		var kf := 1.0 - fposmod((t - 10.8) / 0.2, 1.0)
		if t >= 10.8:
			draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, 0.25 * kf))
	draw_rect(Rect2(0, 0, W, 12), Color.BLACK)
	draw_rect(Rect2(0, H - 16, W, 16), Color.BLACK)
	var cap := "MEPH GOES OUT DANCING. HE IS LOVING IT."
	if t >= 4.5:
		cap = "SOMEBODY HAS A QUESTION."
	if t >= 8.4:
		cap = "HE LOOKS AROUND. EVERYONE IS HAVING SUCH FUN."
	if t >= 10.5:
		cap = ""
	if after:
		cap = "RIGHT. WHERE WERE WE?"
	txt(cap, 160, H - 12, c_grey, 1, 1)
	var fo := clampf((t - 18.0) / 0.4, 0.0, 1.0)
	if fo > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, fo))


# A dancer in spandex, built from limbs so the moves can get as silly as the tempo.
func spandex(at: Vector2, suit: Color, warm: Color, hair: Color, girl: bool, ph: float, lv: int, mir: float) -> void:
	var skin := Color(0.97, 0.8, 0.66)
	var hop := absf(sin(ph * PI)) * (1.0 + lv * 3.0)
	var rot := 0.0
	var oy := 0.0
	if lv >= 4:
		# cartwheels
		rot = ph * PI * 0.5 * mir
		oy = 15.0
	var sway := sin(ph * PI * 0.5) * (3.0 + lv * 4.0) * mir
	draw_set_transform(at + Vector2(sway, -hop - oy * 2.0), rot, Vector2(2.0 * mir, 2.0))
	var k := sin(ph * PI)
	var kick: float = [0.25, 0.7, 1.35, 1.55, 1.6][lv]
	var hip := Vector2(0, -12 + oy)
	var sh := Vector2(0, -21 + oy)
	var la := 0.15 + maxf(0.0, k) * kick
	var ra := -0.15 + minf(0.0, k) * kick
	if lv >= 3 and hop > lv * 2.0:
		# the splits, in the air
		la = 1.45
		ra = -1.45
	for sd in 2:
		var ang := la if sd == 0 else ra
		var h0 := hip + Vector2(2.0 if sd == 0 else -2.0, 0)
		var foot := h0 + Vector2(sin(ang), cos(ang)) * 12.0
		draw_line(h0, foot, suit, 3.0)
		draw_line(h0.lerp(foot, 0.55), foot, warm, 3.0)
		draw_rect(Rect2(foot.x - 1, foot.y - 1, 3, 2), c_white)
	draw_rect(Rect2(-4, -22 + oy, 8, 11), suit)
	draw_rect(Rect2(-4, -15 + oy, 8, 2), warm)
	var al := 0.6 + 0.4 * k
	var ar := 0.6 - 0.4 * k
	if lv == 1:
		al = 1.6 + 1.2 * k
		ar = 1.6 - 1.2 * k
	elif lv == 2:
		al = 2.6 + 0.4 * sin(ph * TAU)
		ar = 2.6 - 0.4 * sin(ph * TAU)
	elif lv >= 3:
		al = ph * TAU
		ar = ph * TAU + PI
	for sd in 2:
		var ang2 := al if sd == 0 else ar
		var s0 := sh + Vector2(4.0 if sd == 0 else -4.0, 0)
		var hand := s0 + Vector2((1.0 if sd == 0 else -1.0) * sin(ang2), cos(ang2)) * 10.0
		draw_line(s0, hand, skin, 2.0)
		draw_rect(Rect2(hand.x - 1, hand.y - 1, 3, 3), warm)
	draw_rect(Rect2(-4, -30 + oy, 8, 8), skin)
	draw_rect(Rect2(-5, -32 + oy, 10, 4), hair)
	draw_rect(Rect2(-5, -28 + oy, 10, 1), warm)
	if girl:
		draw_rect(Rect2(-8, -31 + oy + roundf(k * 2.0), 4, 8), hair)
	else:
		draw_rect(Rect2(0, -25 + oy, 4, 1), hair)
	draw_rect(Rect2(1, -27 + oy, 1, 2), c_dark)
	draw_rect(Rect2(-2, -27 + oy, 1, 2), c_dark)
	draw_rect(Rect2(-1, -24 + oy, 3, 1), Color(0.75, 0.25, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func jz_meph(at: Vector2, ph: float, lv: int, gt: float) -> void:
	var hop := absf(sin(ph * PI)) * (2.0 + lv * 5.0)
	var fr := 7 if int(ph) % 2 == 0 else (0 if lv < 2 else 4)
	var face := 1.0 if int(ph / 2.0) % 2 == 0 else -1.0
	var sx := 2.0 * face
	var sy := 2.0
	var rot := 0.0
	var org := Vector2(-26, -52)
	var p := at + Vector2(sin(ph * PI * 0.5) * (5.0 + lv * 7.0), -hop)
	if lv >= 2:
		sy = 2.0 + sin(ph * TAU) * 0.35
	if lv >= 3:
		# spinning on the spot
		sx = 2.0 * cos(ph * PI)
		if absf(sx) < 0.3:
			sx = 0.3
	if lv >= 4:
		rot = -ph * PI * 0.5
		org = Vector2(-32, -28)
		p += Vector2(0, -56)
	draw_set_transform(p.round(), rot, Vector2(sx, sy))
	draw_texture_rect_region(tex_meph, Rect2(org, Vector2(64, 56)), Rect2(fr * 64, 112, 64, 56))
	# sweatband
	draw_rect(Rect2(org.x + 16, org.y + 17, 21, 3), Color(1.0, 0.4, 0.8))
	draw_rect(Rect2(org.x + 16, org.y + 18, 21, 1), c_white)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if lv >= 3:
		sparkles(p + (Vector2(0, 50) if lv >= 4 else Vector2.ZERO), 2.0, gt, 24)


func draw_studio(ph: float, lv: int, gt: float) -> void:
	var pulse := 1.0 - fposmod(ph, 1.0)
	draw_rect(Rect2(0, 0, W, 132), Color(0.96, 0.8, 0.86))
	for i in 5:
		# the mirrors
		draw_rect(Rect2(8 + i * 62, 40, 56, 74), Color(0.55, 0.7, 0.85))
		draw_rect(Rect2(10 + i * 62, 42, 52, 70), Color(0.78, 0.9, 0.98))
		draw_line(Vector2(16 + i * 62, 104), Vector2(40 + i * 62, 46), Color(1, 1, 1, 0.6), 2.0)
	draw_rect(Rect2(0, 96, W, 2), Color(0.6, 0.42, 0.3))
	txto("JAZZERCISE!", 160, 16, [Color(1.0, 0.3, 0.7), Color(0.2, 0.8, 1.0), Color(1.0, 0.8, 0.1), Color(0.5, 0.9, 0.3)][int(ph) % 4], 2, 1, c_dark)
	draw_rect(Rect2(0, 132, W, 92), Color(0.78, 0.6, 0.4))
	for i in 9:
		draw_rect(Rect2(0, 132 + i * 11, W, 1), Color(0.66, 0.48, 0.3))
	# the tape deck, thumping
	draw_rect(Rect2(280, 116, 34, 18), c_dark)
	draw_rect(Rect2(281, 117, 32, 16), Color(0.3, 0.3, 0.36))
	for sd in 2:
		oval(Vector2(289 + sd * 16, 125), 4.0 + pulse * 2.0, 4.0 + pulse * 2.0, c_dark)
	for i in 6:
		# party lights on the wall, in time
		var lc: Color = [Color(1.0, 0.3, 0.7), Color(0.2, 0.8, 1.0), Color(1.0, 0.8, 0.1)][(i + int(ph)) % 3]
		oval(Vector2(26 + i * 54, 34), 4.0, 4.0, Color(lc, 0.4 + 0.6 * pulse))
	if lv >= 3:
		draw_rect(Rect2(0, 0, W, H), Color([Color(1.0, 0.3, 0.7), Color(0.2, 0.8, 1.0), Color(1.0, 0.8, 0.1)][int(ph) % 3], 0.12 * pulse * (lv - 2)))


func draw_jazz() -> void:
	var gt := Time.get_ticks_msec() / 1000.0
	if jz_stage == 0:
		draw_club()
		return
	if jz_stage == 1:
		draw_studio(gt * 2.0, 0, gt)
		draw_rect(Rect2(30, 34, 260, 150), c_dark)
		draw_rect(Rect2(32, 36, 256, 146), Color(0.16, 0.05, 0.2, 0.97))
		txto("THE CLASS", 160, 42, Color(1.0, 0.4, 0.8), 2, 1, c_dark)
		spandex(Vector2(70, 128), Color(1.0, 0.3, 0.7), Color(1.0, 0.9, 0.2), Color(1.0, 0.85, 0.3), true, gt * 2.0, 1, 1.0)
		spandex(Vector2(250, 128), Color(0.2, 0.7, 1.0), Color(0.6, 1.0, 0.3), Color(0.35, 0.2, 0.1), false, gt * 2.0, 1, -1.0)
		txt("PRESS SPACE AS EACH NOTE", 160, 70, c_white, 1, 1)
		txt("CROSSES THE RING", 160, 81, c_white, 1, 1)
		txt("5 MISSES AND YOU", 160, 98, c_yellow, 1, 1)
		txt("ARE OUT OF THE CLASS", 160, 109, c_yellow, 1, 1)
		txt("IT GETS FASTER. SO DOES EVERYBODY.", 160, 142, Color(0.7, 0.95, 1.0), 1, 1)
		if fmod(jz_t, 0.9) < 0.6:
			txts("CLICK TO START", 160, 164, c_yellow, 1, 1)
		return
	if jz_stage == 4:
		draw_jz_rage()
		return
	if jz_stage == 3 and not jz_won:
		draw_park(gt, gt * 2.0)
		jz_card()
		return
	var lv := jz_lv()
	var ph := jz_beat
	draw_studio(ph, lv, gt)
	spandex(Vector2(78, 190), Color(1.0, 0.3, 0.7), Color(1.0, 0.9, 0.2), Color(1.0, 0.85, 0.3), true, ph, lv, 1.0)
	spandex(Vector2(244, 190), Color(0.2, 0.7, 1.0), Color(0.6, 1.0, 0.3), Color(0.35, 0.2, 0.1), false, ph + 1.0, lv, -1.0)
	jz_meph(Vector2(160, 192), ph, lv, gt)
	# the note track
	var ly := 198.0
	draw_rect(Rect2(0, ly, W, 26), Color(0.08, 0.05, 0.16, 0.92))
	draw_rect(Rect2(0, ly, W, 1), Color(1.0, 0.4, 0.8))
	var rx := 52.0
	var ppb := 44.0
	var win := jz_win()
	draw_rect(Rect2(rx - win * ppb, ly + 2, win * ppb * 2.0, 22), Color(1, 1, 1, 0.12))
	for n: Array in jz_notes:
		var nx := rx + (float(n[0]) - jz_beat) * ppb
		if nx > -10.0 and nx < W + 10.0 and int(n[1]) != 1:
			var nc := Color(0.4, 0.4, 0.5) if int(n[1]) == 2 else (Color(1.0, 0.8, 0.1) if fmod(float(n[0]), 1.0) == 0.0 else Color(0.3, 0.9, 1.0))
			draw_rect(Rect2(roundf(nx) - 5, ly + 7, 10, 12), c_dark)
			draw_rect(Rect2(roundf(nx) - 4, ly + 8, 8, 10), nc)
			draw_rect(Rect2(roundf(nx) - 2, ly + 10, 3, 3), c_white)
	var ring := c_white if fposmod(ph, 1.0) < 0.15 else Color(1.0, 0.4, 0.8)
	draw_rect(Rect2(rx - 8, ly + 4, 16, 2), ring)
	draw_rect(Rect2(rx - 8, ly + 20, 16, 2), ring)
	draw_rect(Rect2(rx - 8, ly + 4, 2, 18), ring)
	draw_rect(Rect2(rx + 6, ly + 4, 2, 18), ring)
	if jz_fb_t < 0.6:
		var fc := c_red
		if jz_fb == "PERFECT!":
			fc = c_yellow
		elif jz_fb == "GOOD":
			fc = c_green
		txto(jz_fb, rx + 26, ly - 14 - roundf(jz_fb_t * 16.0), fc, 1, 0, c_dark)
	# the count-in, and the name of each stretch as it starts
	if jz_stage == 2:
		if ph < 4.0:
			txto(["5", "6", "7", "8!"][clampi(int(ph), 0, 3)], 160, 60, c_yellow, 4, 1, c_dark)
		elif fposmod(ph, 50.0) < 6.0 or (lv == 0 and ph < 10.0):
			txto(JZ_LV[lv], 160, 62, c_white if int(ph * 2.0) % 2 == 0 else c_yellow, 2, 1, c_dark)
	# score line
	draw_rect(Rect2(0, 0, W, 11), Color(0.08, 0.05, 0.16, 0.92))
	txt("SCORE %d" % jz_score, 3, 2, c_white)
	txt("STREAK %d" % jz_streak, 122, 2, c_yellow)
	txt("%d BPM" % int(120.0 * jz_pitch()), 214, 2, Color(0.4, 0.9, 1.0))
	for i in 5:
		txt("X" if i < jz_miss else "-", 276 + i * 8, 2, c_red if i < jz_miss else c_grey)
	if jz_stage == 3:
		jz_card()


func jz_card() -> void:
	var lv := jz_lv()
	if true:
		draw_rect(Rect2(40, 44, 240, 104), c_dark)
		draw_rect(Rect2(42, 46, 236, 100), Color(0.16, 0.05, 0.2, 0.96))
		txto("CLASS COMPLETE!" if jz_won else "OUT OF THE CLASS", 160, 52, c_yellow if jz_won else c_red, 2, 1, c_dark)
		txt("SCORE", 70, 78, c_white)
		txt("%d" % jz_score, 250, 78, c_white, 1, 2)
		txt("LONGEST STREAK", 70, 90, c_white)
		txt("%d" % jz_best, 250, 90, c_white, 1, 2)
		txt("TOP TEMPO", 70, 102, c_white)
		txt("%d BPM" % int(120.0 * jz_pitch()), 250, 102, c_white, 1, 2)
		txt("REACHED", 70, 114, c_white)
		txt(JZ_LV[lv], 250, 114, Color(1.0, 0.4, 0.8), 1, 2)
		if fmod(jz_t, 0.9) < 0.6 and jz_t > 1.0:
			txts("CLICK TO CONTINUE", 160, 132, c_white, 1, 1)


# ------------------------------------------------------------------ Ctrl+D D P: the sparkle vampire
# stages: 0 intro, 1 rules card, 2 hiding, 3 found + rating, 4 he deals with her, 5 mash, 6 the jump, 7 result
const G_CALLS := ["GARY?", "GARY, DEAR?", "COME TO NANA, GARY", "YOU'D BE MY 18TH GARY", "I KEPT ALL THE OTHERS", "IS THAT YOU, GARY?", "I ONLY WANT A HUG", "GARY NEVER SPARKLED"]


func start_ddp(stage: int) -> void:
	screen = SC_DDP
	meph_on = true
	armed = false
	cparts.clear()
	cstains.clear()
	ddp_bodies.clear()
	if stage <= 1:
		ddp_power = 1.0
	ddp_set(stage)


func ddp_set(stage: int) -> void:
	ddp_stage = stage
	ddp_t = 0.0
	if stage == 1:
		ddp_trees = [Vector2(60, 84), Vector2(128, 70), Vector2(204, 88), Vector2(270, 72), Vector2(92, 132), Vector2(166, 124), Vector2(238, 140), Vector2(48, 180), Vector2(122, 186), Vector2(196, 180), Vector2(282, 186)]
		ddp_pos = Vector2(40, 120)
		ddp_g = Vector2(296, 120)
		ddp_ggoal = ddp_g
		ddp_gdir = Vector2.LEFT
		ddp_gwait = 1.0
		ddp_gsay = 2.0
		ddp_seen = 0.0
		ddp_time = 0.0
		ddp_power = 1.0
		texts.clear()
	elif stage == 5:
		ddp_taps = 0
		cparts.clear()
		cstains.clear()
		ddp_bodies.clear()
		ddp_hit = false
		sfx("cheer")
	elif stage == 6:
		var sc := ddp_taps * ddp_power
		ddp_tier = 0 if sc < 40.0 else (1 if sc < 100.0 else (2 if sc < 200.0 else 3))
		ddp_hit = false
		ddp_cut = -1.0
		ddp_cut_done = false
		sfx("go")


func ddp_key(key: int) -> void:
	if key == KEY_SPACE and ddp_stage == 5:
		if ddp_t >= 1.0 and ddp_t < 6.0:
			ddp_taps += 1
			shake_t = 0.05
			shake_amp = 1.0
	elif key == KEY_SPACE or key == KEY_ENTER:
		ddp_click()
	elif key == KEY_ESCAPE:
		screen = SC_TITLE
		scr_t = 0.0


func ddp_click() -> void:
	if ddp_stage == 0 and ddp_t > 0.5:
		ddp_set(1)
	elif ddp_stage == 1 and ddp_t > 0.4:
		ddp_set(2)
	elif ddp_stage == 7 and ddp_t > 1.0:
		screen = SC_TITLE
		scr_t = 0.0


func ddp_sees() -> bool:
	var to := ddp_pos - ddp_g
	var d := to.length()
	if d < 13.0:
		return true
	var rng := minf(150.0, 78.0 + ddp_time * 0.9)
	if d > rng or ddp_gdir.dot(to / d) < 0.5:
		return false
	for tr: Vector2 in ddp_trees:
		# a trunk between them hides him
		var c := tr + Vector2(0, -3)
		var u := clampf((c - ddp_g).dot(to) / (d * d), 0.0, 1.0)
		if (ddp_g + to * u).distance_to(c) < 8.0 and u > 0.05:
			return false
	return true


func gore_step(dt: float) -> void:
	var i := cparts.size() - 1
	while i >= 0:
		var q := cparts[i]
		q.p += q.v * dt
		q.v.y += 330.0 * dt
		q.life -= dt
		if q.life <= 0.0 or q.p.y > H + 4.0 or q.p.x < -4.0 or q.p.x > W + 4.0:
			if q.life <= 0.0 and cstains.size() < 900 and randf() < 0.7:
				cstains.append([q.p.round(), q.s + randi_range(1, 4), randf() < 0.35])
			cparts.remove_at(i)
		i -= 1
	for b: Dictionary in ddp_bodies:
		b["p"] = (b["p"] as Vector2) + (b["v"] as Vector2) * dt
		b["v"] = (b["v"] as Vector2) + Vector2(0, 330.0 * dt)
		b["r"] = float(b["r"]) + float(b["w"]) * dt


func draw_gore_layer() -> void:
	for stn: Array in cstains:
		var sp0: Vector2 = stn[0]
		var ss0: int = stn[1]
		draw_rect(Rect2(sp0.x, sp0.y, ss0, ss0), Color(0.52, 0.02, 0.08) if stn[2] else Color(0.76, 0.05, 0.1))
		if ss0 > 4:
			draw_rect(Rect2(sp0.x + 1, sp0.y + ss0, 2, ss0 + 2), Color(0.76, 0.05, 0.1))
	for b: Dictionary in ddp_bodies:
		draw_set_transform(b["p"], float(b["r"]), Vector2.ONE)
		draw_texture_rect_region(tex_kids, Rect2(-16, -16, 32, 32), Rect2(8 * 32, int(b["row"]) * 32, 32, 32), Color(1.0, 0.6, 0.6))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for q in cparts:
		draw_rect(Rect2(roundf(q.p.x), roundf(q.p.y), q.s, q.s), q.col)


func ddp_update(dt: float) -> void:
	var was := ddp_t
	ddp_t += dt
	gore_step(dt)
	var i := texts.size() - 1
	while i >= 0:
		texts[i]["t"] = float(texts[i]["t"]) + dt
		i -= 1
	match ddp_stage:
		0:
			if was < 0.8 and ddp_t >= 0.8:
				sfx("shing")
			if was < 3.2 and ddp_t >= 3.2:
				sfx("glitter")
			if was < 3.9 and ddp_t >= 3.9:
				sfx("glitter")
			if was < 5.2 and ddp_t >= 5.2:
				sfx("win")
			if ddp_t >= 8.2:
				ddp_set(1)
		2:
			ddp_time += dt
			ddp_power = 1.0 + ddp_time * 0.1
			# him
			var d := Vector2.ZERO
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				d.x -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				d.x += 1.0
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				d.y -= 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				d.y += 1.0
			if autoplay:
				d = (ddp_pos - ddp_g).normalized()
			if d != Vector2.ZERO:
				ddp_pos += d.normalized() * 62.0 * dt * Vector2(1.0, 0.8)
				ddp_walk += dt
				if d.x != 0.0:
					ddp_face = 1 if d.x > 0.0 else -1
			ddp_pos.x = clampf(ddp_pos.x, 12.0, 308.0)
			ddp_pos.y = clampf(ddp_pos.y, 52.0, 204.0)
			for tr: Vector2 in ddp_trees:
				var off := ddp_pos - (tr + Vector2(0, -2))
				if off.length() < 7.0:
					ddp_pos = tr + Vector2(0, -2) + (off.normalized() if off.length() > 0.1 else Vector2.DOWN) * 7.0
			# her
			var spd := minf(64.0, 24.0 + ddp_time * 0.55)
			var to := ddp_ggoal - ddp_g
			if to.length() < 3.0:
				ddp_gwait -= dt
				# a slow look round while she stands
				ddp_gdir = ddp_gdir.rotated(dt * 1.9)
				if ddp_gwait <= 0.0:
					ddp_gwait = randf_range(0.5, 1.4)
					var nose := minf(0.85, 0.3 + ddp_time * 0.012)
					if randf() < nose:
						# she can smell glitter
						ddp_ggoal = ddp_pos + Vector2.from_angle(randf() * TAU) * randf_range(10.0, maxf(14.0, 70.0 - ddp_time))
					else:
						ddp_ggoal = Vector2(randf_range(20, 300), randf_range(60, 196))
					ddp_ggoal.x = clampf(ddp_ggoal.x, 14.0, 306.0)
					ddp_ggoal.y = clampf(ddp_ggoal.y, 56.0, 202.0)
			else:
				ddp_g += to.normalized() * spd * dt
				ddp_gdir = ddp_gdir.lerp(to.normalized(), 1.0 - exp(-5.0 * dt)).normalized()
			ddp_gsay -= dt
			if ddp_gsay <= 0.0:
				ddp_gsay = randf_range(2.5, 4.5)
				texts.clear()
				texts.append({"p": Vector2.ZERO, "s": G_CALLS[randi() % G_CALLS.size()], "c": c_white, "t": 0.0})
			if ddp_sees():
				ddp_seen += dt / 0.45
				ddp_ggoal = ddp_pos
				ddp_gwait = 0.3
			else:
				ddp_seen = maxf(0.0, ddp_seen - dt * 0.8)
			if ddp_seen >= 1.0:
				sfx("gasp")
				sfx("shing")
				shake_t = 0.3
				shake_amp = 3.0
				ddp_set(3)
		3:
			if was < 1.2 and ddp_t >= 1.2:
				sfx("win")
			if ddp_t >= 4.2:
				ddp_set(4)
		4:
			if was < 0.5 and ddp_t >= 0.5:
				sfx("slash")
				shake_t = 0.5
				shake_amp = 4.0
				blood_burst(ddp_g + Vector2(0, -8), 200, false)
				tally("gary")
				tally("meph")
			if was < 1.6 and ddp_t >= 1.6:
				sfx("laugh")
			if was < 2.8 and ddp_t >= 2.8:
				sfx("fire")
			if ddp_t >= 3.6:
				ddp_set(5)
		5:
			if autoplay and ddp_t >= 1.0 and ddp_t < 6.0 and randf() < 0.2:
				ddp_taps += 1
			if ddp_t >= 6.0:
				ddp_set(6)
		6:
			if ddp_cut >= 0.0:
				# the jump waits while the belt has its moment
				var cw := ddp_cut
				ddp_cut += dt
				ddp_t = was
				if cw < 0.9 and ddp_cut >= 0.9:
					sfx("select")
				if cw < 2.3 and ddp_cut >= 2.3:
					sfx("hit")
					sfx("splat")
					shake_t = 0.25
					shake_amp = 3.0
				if ddp_cut >= 4.6:
					ddp_cut = -1.0
				return
			if not ddp_cut_done and ddp_t >= 1.3:
				ddp_cut_done = true
				ddp_cut = 0.0
				sfx("shing")
				return
			var dur: float = [1.1, 1.7, 3.4, 6.4][ddp_tier]
			var land := 1.0 + dur
			if was < 1.0 and ddp_t >= 1.0:
				sfx("throw")
				if ddp_tier >= 2:
					sfx("fire")
			if ddp_tier == 3 and was < 3.0 and ddp_t >= 3.0:
				sfx("glitter")
			if not ddp_hit and ddp_t >= land:
				ddp_hit = true
				sfx("slash")
				sfx("hit")
				sfx("rumble")
				tally("crowd", 12)
				tally("meph", 12)
				shake_t = [0.5, 0.8, 1.2, 1.8][ddp_tier]
				shake_amp = [3.0, 4.0, 6.0, 8.0][ddp_tier]
				for j in [1, 2, 3, 5][ddp_tier]:
					blood_burst(Vector2(248, 172), 170, true)
				blood_burst(Vector2(248, 160), 120, false)
				for j in [2, 4, 7, 11][ddp_tier]:
					ddp_bodies.append({"p": Vector2(randf_range(210, 290), 168.0), "v": Vector2(randf_range(-150, 150), -randf_range(120, 330) * (1.0 + ddp_tier * 0.25)), "r": 0.0, "w": randf_range(-9.0, 9.0), "row": crow(PERSON + j % 4) * 2 + j % 2})
			if ddp_hit and ddp_tier >= 2 and ddp_t < land + 2.2:
				# it keeps coming down
				for j in ddp_tier * 3:
					var q := Part.new()
					q.p = Vector2(randf_range(0, W), -4.0)
					q.v = Vector2(randf_range(-20, 20), randf_range(120, 320))
					q.life = randf_range(0.5, 1.2)
					q.s = randi_range(2, 4)
					q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
					cparts.append(q)
			if ddp_hit and was < land + 1.0 and ddp_t >= land + 1.0:
				sfx("laugh" if ddp_tier < 2 else "meph")
			var hold: float = [2.2, 2.8, 3.8, 5.0][ddp_tier]
			if ddp_t >= land + hold:
				ddp_set(7)
				sfx("win")


func sparkles(at: Vector2, sc: float, t: float, n: int) -> void:
	for i in n:
		var hx := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var hy := fposmod(sin(i * 78.233) * 24634.6345, 1.0)
		var ph := fposmod(t * (1.3 + hx) + i * 0.37, 1.0)
		if ph < 0.35:
			var q := at + Vector2((hx - 0.5) * 30.0, -6.0 - hy * 40.0) * sc
			var col := Color(1, 1, 1) if i % 3 != 0 else Color(0.7, 0.95, 1.0)
			draw_rect(Rect2(roundf(q.x), roundf(q.y), sc, sc), col)
			if ph < 0.12:
				draw_rect(Rect2(roundf(q.x) - sc, roundf(q.y), sc * 3.0, sc), col)
				draw_rect(Rect2(roundf(q.x), roundf(q.y) - sc, sc, sc * 3.0), col)


# The Bone Collector: a sweet little old lady. The saw is for Gary.
func granny(at: Vector2, face: int, t: float, sc: float, walking: bool) -> void:
	var bob := roundf(absf(sin(t * 7.0))) if walking else 0.0
	draw_set_transform(at.round() + Vector2(0, -bob * sc), 0.0, Vector2(sc * face, sc))
	draw_rect(Rect2(-5, -1, 4, 2), c_dark)
	draw_rect(Rect2(1, -1, 4, 2), c_dark)
	# dress and shawl
	draw_rect(Rect2(-7, -14, 14, 14), c_dark)
	draw_rect(Rect2(-6, -13, 12, 12), Color(0.62, 0.5, 0.78))
	for i in 3:
		draw_rect(Rect2(-5 + i * 4, -8 + (i % 2) * 3, 1, 1), Color(0.95, 0.9, 0.6))
	draw_rect(Rect2(-7, -15, 14, 5), Color(0.9, 0.78, 0.85))
	draw_rect(Rect2(-6, -11, 12, 1), Color(0.75, 0.6, 0.72))
	# head, bun, glasses, the kindest smile
	draw_rect(Rect2(-5, -24, 10, 10), c_dark)
	draw_rect(Rect2(-4, -23, 8, 8), Color(0.98, 0.84, 0.74))
	draw_rect(Rect2(-5, -25, 10, 4), Color(0.86, 0.86, 0.9))
	draw_rect(Rect2(-7, -27, 5, 5), c_dark)
	draw_rect(Rect2(-6, -26, 3, 3), Color(0.86, 0.86, 0.9))
	draw_rect(Rect2(-2, -20, 3, 3), Color(0.75, 0.9, 1.0))
	draw_rect(Rect2(2, -20, 3, 3), Color(0.75, 0.9, 1.0))
	draw_rect(Rect2(-1, -19, 1, 1), c_dark)
	draw_rect(Rect2(3, -19, 1, 1), c_dark)
	draw_rect(Rect2(-3, -17, 1, 1), Color(1.0, 0.6, 0.6))
	draw_rect(Rect2(0, -16, 3, 1), Color(0.7, 0.25, 0.3))
	# the bone saw
	draw_rect(Rect2(6, -13, 3, 4), Color(0.45, 0.28, 0.18))
	draw_rect(Rect2(8, -15, 11, 5), c_dark)
	draw_rect(Rect2(9, -14, 9, 3), Color(0.82, 0.84, 0.9))
	for i in 5:
		draw_rect(Rect2(9 + i * 2, -11, 1, 1), Color(0.82, 0.84, 0.9))
	draw_rect(Rect2(14, -14, 4, 2), Color(0.7, 0.05, 0.1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func woods_bg(night: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.08, 0.2))
	for i in 30:
		draw_rect(Rect2(fposmod(i * 67.0, 320.0), fposmod(i * 29.0, 40.0), 1, 1), Color(1, 1, 1, 0.7))
	oval(Vector2(262, 26), 13.0, 13.0, Color(0.95, 0.95, 0.85))
	for i in 20:
		var tx := i * 17.0 - 6.0
		var th := 26.0 + fposmod(i * 37.0, 18.0)
		draw_colored_polygon(PackedVector2Array([Vector2(tx, 48), Vector2(tx + 9, 48 - th), Vector2(tx + 18, 48)]), Color(0.05, 0.14, 0.14))
	draw_rect(Rect2(0, 46, W, H - 46), Color(0.72, 0.79, 0.93).darkened(night))
	for i in 40:
		draw_rect(Rect2(fposmod(i * 83.0, 320.0), 52.0 + fposmod(i * 47.0, 160.0), 5, 1), Color(0.62, 0.7, 0.88).darkened(night))


func ddp_tree(tp: Vector2) -> void:
	var tt: Texture2D = tex_obs["tree"]
	draw_texture(tt, Vector2(tp.x - floorf(tt.get_width() / 2.0), tp.y - tt.get_height() + 1))


func ddp_meph(at: Vector2, fr: int, face: int, sc: float, armed_row: bool, t: float, glit: bool) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(sc * face, sc))
	draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(fr * 64, 0 if armed_row else 112, 64, 56))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if armed_row:
		sword_fire(at.round(), fr, float(face), sc)
	if glit:
		sparkles(at, sc, t, 26)


func draw_ddp() -> void:
	var t := ddp_t
	var gt := Time.get_ticks_msec() / 1000.0
	match ddp_stage:
		0:
			if t < 2.6:
				# the teeth
				draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.02, 0.1))
				rays(Vector2(160, 110), Color(0.2, 0.05, 0.25), t)
				var c := Vector2(150, 156)
				draw_set_transform(c, 0.0, Vector2(6, 6))
				draw_texture_rect_region(tex_meph, Rect2(-19, -22, 38, 30), Rect2(8, 122, 38, 30))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				var grow := clampf((t - 0.8) / 1.2, 0.0, 1.0)
				var fl := roundf(grow * 26.0)
				for fx0: float in [0.0, 24.0]:
					draw_rect(Rect2(c.x - 7.0 + fx0, c.y - 24.0, 8, fl + 6.0), c_dark)
					draw_rect(Rect2(c.x - 6.0 + fx0, c.y - 24.0, 6, fl + 2.0), c_white)
					draw_rect(Rect2(c.x - 4.0 + fx0, c.y - 22.0 + fl, 2, 3), c_white)
				if grow >= 1.0 and fmod(t, 0.3) < 0.15:
					draw_rect(Rect2(c.x + 23, c.y - 6, 2, 2), c_white)
					draw_rect(Rect2(c.x + 21, c.y - 5, 6, 1), c_white)
			else:
				# glitter, a pose, and into the trees
				woods_bg(0.25)
				for i in 9:
					ddp_tree(Vector2(20.0 + i * 36.0, 78.0 + (i % 2) * 8.0))
				var u := t - 2.6
				var mp := Vector2(160, 190)
				var glit := u >= 0.8
				var fr := 0
				var face := 1
				var sc := 2.0
				if u < 0.6:
					fr = 6
				elif u < 1.3:
					fr = 7
				elif u < 2.6:
					fr = 0 if int(u * 6.0) % 2 == 0 else 7
				elif u < 4.0:
					# the pose
					fr = 7 if int(u * 4.0) % 2 == 0 else 4
					face = 1 if int(u * 2.0) % 2 == 0 else -1
				else:
					var run := clampf((u - 4.0) / 1.4, 0.0, 1.0)
					mp = mp.lerp(Vector2(250, 70), run)
					sc = 2.0 - run * 1.2
					fr = [1, 0, 2, 0][int(u * 12.0) % 4]
				if u >= 0.6 and u < 3.0:
					# thrown up, coming down all over him
					for i in 60:
						var hx := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
						var gy := fposmod((u - 0.6) * (0.5 + hx * 0.6) + i * 0.031, 1.0)
						var gp := Vector2(160.0 + (hx - 0.5) * 90.0 * minf(1.0, (u - 0.6) * 2.0), 70.0 + gy * 120.0)
						var gc: Color = [Color(1, 1, 1), Color(1.0, 0.7, 0.95), Color(0.7, 0.95, 1.0), Color(1.0, 0.95, 0.5)][i % 4]
						draw_rect(Rect2(roundf(gp.x), roundf(gp.y), 2, 2), gc)
				if u < 5.3:
					draw_set_transform(mp.round(), 0.0, Vector2(sc * face, sc))
					draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(fr * 64, 112, 64, 56))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					if glit:
						sparkles(mp, sc, gt, 34)
				if u >= 2.6 and u < 4.0:
					txto("FABULOUS", 160, 60, Color(1.0, 0.7, 0.95), 3, 1, c_dark)
		1:
			draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.05, 0.14))
			txto("THE BONE COLLECTOR", 160, 24, c_red, 2, 1, c_dark)
			granny(Vector2(156, 122), 1, gt, 3.0, false)
			txt("SUCH A SWEET OLD LADY. SHE HAS COLLECTED", 160, 132, c_white, 1, 1)
			txt("17 HUSBANDS SO FAR. EVERY ONE NAMED GARY.", 160, 143, c_white, 1, 1)
			txt("SHE IS LOOKING FOR NUMBER 18.", 160, 154, c_yellow, 1, 1)
			txt("WASD: SNEAK   KEEP A TREE BETWEEN YOU AND HER", 160, 174, Color(0.7, 0.95, 1.0), 1, 1)
			txt("THE LONGER YOU LAST, THE MORE POWER YOU GAIN", 160, 185, Color(0.7, 0.95, 1.0), 1, 1)
			if fmod(t, 0.9) < 0.6:
				txts("CLICK TO START", 160, 202, c_yellow, 1, 1)
		2, 3, 4:
			woods_bg(0.35)
			for i in 17:
				# the Garys so far
				var gp2 := Vector2(18.0 + fposmod(i * 71.0, 290.0), 62.0 + fposmod(i * 53.0, 140.0))
				draw_rect(Rect2(gp2.x, gp2.y - 5, 1, 6), Color(0.85, 0.85, 0.8))
				draw_rect(Rect2(gp2.x - 2, gp2.y - 3, 5, 1), Color(0.85, 0.85, 0.8))
			var hiding := ddp_stage == 2
			if hiding or ddp_stage == 3:
				# what she can see
				var rng := minf(150.0, 78.0 + ddp_time * 0.9)
				var pts := PackedVector2Array([ddp_g + Vector2(0, -8)])
				for i in 9:
					pts.append(ddp_g + Vector2(0, -8) + ddp_gdir.rotated(lerpf(-PI / 3.0, PI / 3.0, i / 8.0)) * rng)
				draw_colored_polygon(pts, Color(1.0, 0.95, 0.5, 0.1 + 0.25 * clampf(ddp_seen, 0.0, 1.0)))
			var items: Array = []
			for tr: Vector2 in ddp_trees:
				items.append([tr.y, 0, tr])
			items.append([ddp_pos.y, 1, 0])
			if not (ddp_stage == 4 and t >= 0.5):
				items.append([ddp_g.y, 2, 0])
			items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
			for it: Array in items:
				if it[1] == 0:
					ddp_tree(it[2])
				elif it[1] == 1:
					var mfr: int = [1, 0, 2, 0][int(ddp_walk * 9.0) % 4]
					var mpos := ddp_pos
					var armed_m := false
					if ddp_stage == 4:
						armed_m = true
						mfr = 4 if t < 1.6 else (7 if int(t * 6.0) % 2 == 0 else 0)
						if t < 0.5:
							mpos = ddp_pos.lerp(ddp_g + Vector2(-16.0 * ddp_face, 0), t / 0.5)
							mfr = 3
						else:
							mpos = ddp_g + Vector2(-16.0 * ddp_face, 0)
						if t >= 2.8:
							fire_column(mpos, 30.0, sin(clampf((t - 2.8) / 0.8, 0.0, 1.0) * PI) * 90.0, gt)
					if not (ddp_stage == 4 and t >= 3.1):
						ddp_meph(mpos, mfr, ddp_face, 1.0, armed_m, gt, true)
				else:
					granny(ddp_g, 1 if ddp_gdir.x >= 0.0 else -1, gt, 1.0, ddp_stage == 2 and ddp_g.distance_to(ddp_ggoal) > 3.0)
					if ddp_seen > 0.0 and hiding:
						txto("!", ddp_g.x, ddp_g.y - 46, c_red, 2, 1, c_dark)
					if texts.size() > 0 and float(texts[0]["t"]) < 2.0 and hiding:
						var sy := String(texts[0]["s"])
						txto(sy, clampf(ddp_g.x, sy.length() * 3.0 + 4.0, 316.0 - sy.length() * 3.0), maxf(18.0, ddp_g.y - 38.0), c_white, 1, 1, c_dark)
			if ddp_stage == 4 and t >= 0.5:
				# all that is left: one more for the collection
				for i in 5:
					draw_rect(Rect2(ddp_g.x - 8 + i * 3, ddp_g.y - 2 - (i % 2) * 2, 5, 2), Color(0.92, 0.9, 0.82))
				draw_rect(Rect2(ddp_g.x + 6, ddp_g.y - 4, 9, 3), Color(0.82, 0.84, 0.9))
			draw_gore_layer()
			draw_rect(Rect2(0, 0, W, 14), Color(0.05, 0.05, 0.14))
			txt("POWER X%.1f" % ddp_power, 4, 3, c_yellow)
			txt("%d SECONDS" % int(ddp_time), 316, 3, c_white, 1, 2)
			if hiding:
				draw_rect(Rect2(110, 3, 100, 8), c_dark)
				draw_rect(Rect2(111, 4, roundf(98.0 * clampf(ddp_seen, 0.0, 1.0)), 6), c_red)
				if ddp_time < 4.0:
					txts("HIDE BEHIND THE TREES", 160, 30, c_yellow, 1, 1)
			if ddp_stage == 3:
				draw_rect(Rect2(0, 70, W, 70), Color(0.1, 0.0, 0.05, 0.85))
				txto("FOUND YOU, GARY!" if t < 1.2 else "POWER RATING", 160, 76, c_white if t < 1.2 else c_yellow, 2, 1, c_dark)
				if t >= 1.2:
					var shown := 1.0 + (ddp_power - 1.0) * clampf((t - 1.2) / 1.2, 0.0, 1.0)
					txto("X%.1f" % shown, 160, 98, c_red, 4, 1, c_dark)
		5, 6, 7:
			draw_track()
	var fo := 0.0
	if ddp_stage == 0:
		fo = clampf((t - 7.8) / 0.4, 0.0, 1.0)
	if fo > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, fo))


# One spectator in particular: short red-brown hair and a tight beard of the same.
func beard_guy(at: Vector2, sc: float, rot: float, hit: float) -> void:
	draw_set_transform(at, rot, Vector2(sc, sc))
	var skin := Color(0.96, 0.78, 0.64)
	var hair := Color(0.55, 0.24, 0.12)
	draw_rect(Rect2(-14, 12, 28, 16), Color(0.25, 0.4, 0.7))
	draw_rect(Rect2(-4, 8, 8, 6), skin)
	oval(Vector2(0, -2), 11.0, 13.0, c_dark)
	oval(Vector2(0, -2), 10.0, 12.0, skin)
	# the beard: close to the jaw, neat edges
	for i in 9:
		var a := lerpf(0.25, PI - 0.25, i / 8.0)
		draw_rect(Rect2(cos(a) * 9.0 - 2.0, -2.0 + sin(a) * 11.0 - 2.0, 4, 4), hair)
	draw_rect(Rect2(-5, 3, 10, 2), hair)
	draw_rect(Rect2(-10, -6, 2, 7), hair)
	draw_rect(Rect2(8, -6, 2, 7), hair)
	oval(Vector2(0, -11), 10.0, 5.0, hair)
	draw_rect(Rect2(-10, -11, 20, 3), hair)
	if hit <= 0.0:
		# watching the jump, mouth open
		draw_rect(Rect2(-6, -6, 4, 4), c_white)
		draw_rect(Rect2(2, -6, 4, 4), c_white)
		draw_rect(Rect2(-5, -6, 2, 2), c_dark)
		draw_rect(Rect2(3, -6, 2, 2), c_dark)
		draw_rect(Rect2(-2, 5, 4, 3), Color(0.4, 0.1, 0.12))
	else:
		draw_rect(Rect2(-7, -5, 5, 1), c_dark)
		draw_rect(Rect2(-6, -6, 1, 1), c_dark)
		draw_rect(Rect2(2, -5, 5, 1), c_dark)
		draw_rect(Rect2(6, -6, 1, 1), c_dark)
		# the mouth goes with the cheek
		draw_rect(Rect2(1, 5, 7, 2), Color(0.4, 0.1, 0.12))
		draw_rect(Rect2(6, 4, 3, 4), Color(0.4, 0.1, 0.12))
		# and the cheek keeps the stripe
		draw_rect(Rect2(-9, -1, 9, 3), Color(0.95, 0.4, 0.4, minf(1.0, hit * 2.0)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func belt_strip(pts: PackedVector2Array, wd: float) -> void:
	draw_polyline(pts, c_dark, wd + 2.0)
	draw_polyline(pts, Color(0.45, 0.27, 0.14), wd)
	for i in range(1, pts.size() - 1):
		draw_rect(Rect2(pts[i].x - 1, pts[i].y - 1, 2, 2), Color(0.2, 0.12, 0.08))


func draw_belt_cut() -> void:
	var c := ddp_cut
	var gt := Time.get_ticks_msec() / 1000.0
	if c < 1.7:
		# 1. his waist, mid-air: the buckle gives up
		draw_rect(Rect2(0, 0, W, H), Color(0.45, 0.7, 0.95))
		for i in 14:
			var ly := fposmod(i * 37.0 + c * 40.0, 224.0)
			draw_rect(Rect2(fposmod(i * 71.0, 300.0), ly, 2, 22), Color(1, 1, 1, 0.35))
		draw_set_transform(Vector2(150.0, 250.0 - c * 8.0), 0.0, Vector2(6, 6))
		draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(7 * 64, 112, 64, 56))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var wy := 176.0 - c * 8.0
		var pop := clampf((c - 0.9) / 0.8, 0.0, 1.0)
		if pop <= 0.0:
			belt_strip(PackedVector2Array([Vector2(92, wy), Vector2(150, wy + 3), Vector2(216, wy)]), 9.0)
			draw_rect(Rect2(142, wy - 5, 18, 16), c_dark)
			draw_rect(Rect2(144, wy - 3, 14, 12), Color(1.0, 0.82, 0.2))
			draw_rect(Rect2(148, wy + 1, 6, 4), c_dark)
		else:
			# off it comes, uncoiling to the right
			var pts := PackedVector2Array()
			for i in 9:
				var u := i / 8.0
				pts.append(Vector2(lerpf(150.0, 150.0 + pop * 190.0, u), wy + sin(u * PI * 2.0 + c * 6.0) * 14.0 * pop - u * pop * 40.0))
			belt_strip(pts, 9.0)
			var tip := pts[8]
			draw_rect(Rect2(tip.x - 8, tip.y - 8, 18, 16), c_dark)
			draw_rect(Rect2(tip.x - 6, tip.y - 6, 14, 12), Color(1.0, 0.82, 0.2))
			draw_rect(Rect2(tip.x - 2, tip.y - 2, 6, 4), c_dark)
			if pop < 0.4:
				txto("PING!", 176, wy - 40, c_yellow, 2, 1, c_dark)
		sparkles(Vector2(150, 230), 6.0, gt, 20)
	else:
		# 2. the stands: one face, one belt
		var d := c - 1.7
		var hit_t := 0.6
		draw_rect(Rect2(0, 0, W, H), Color(0.3, 0.32, 0.4))
		for r in 3:
			for i in 9:
				var cc: Color = [Color(0.9, 0.3, 0.3), Color(0.3, 0.6, 0.9), Color(0.95, 0.85, 0.3), Color(0.4, 0.8, 0.5)][(i + r) % 4]
				draw_rect(Rect2(i * 40 - 10 + (r % 2) * 20, 30 + r * 60, 30, 44), cc.darkened(0.5))
				draw_rect(Rect2(i * 40 - 4 + (r % 2) * 20, 12 + r * 60, 18, 18), Color(0.97, 0.82, 0.7).darkened(0.45))
		var rec := clampf((d - hit_t) / 1.9, 0.0, 1.0)
		var ease := 1.0 - (1.0 - rec) * (1.0 - rec)
		# the slow recoil, off to the side
		var gp := Vector2(176.0 + ease * 74.0, 122.0 - sin(ease * PI) * 12.0)
		beard_guy(gp, 5.0, ease * 0.7, d - hit_t)
		if d >= hit_t:
			for i in 7:
				# what left his mouth
				var sv := Vector2.from_angle(-0.5 + i * 0.22) * (30.0 + i * 9.0) * ease
				draw_rect(Rect2(gp.x + 30.0 + sv.x, gp.y + 20.0 + sv.y + ease * ease * 30.0, 3, 3), Color(0.8, 0.92, 1.0, 1.0 - rec))
		var bu := clampf(d / hit_t, 0.0, 1.0)
		var bx := lerpf(-40.0, 150.0, bu) if d < hit_t else 150.0 - (d - hit_t) * 26.0
		var by := 122.0 + (0.0 if d < hit_t else (d - hit_t) * (d - hit_t) * 30.0)
		var bp := PackedVector2Array()
		for i in 8:
			var u2 := i / 7.0
			bp.append(Vector2(bx - 150.0 + u2 * 150.0, by + sin(u2 * PI * 2.0 + c * 5.0) * 12.0 * (1.0 - u2 * 0.6)))
		belt_strip(bp, 12.0)
		draw_rect(Rect2(bx - 10, by - 12, 24, 22), c_dark)
		draw_rect(Rect2(bx - 8, by - 10, 20, 18), Color(1.0, 0.82, 0.2))
		draw_rect(Rect2(bx - 3, by - 4, 9, 6), c_dark)
		var fl := 1.0 - absf(d - hit_t) / 0.12
		if fl > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 0.7 * fl))
		if d >= hit_t and d < hit_t + 1.1:
			txto("THWAP", 120, 44.0 - (d - hit_t) * 10.0, c_yellow, 4, 1, c_dark)
	draw_rect(Rect2(0, 0, W, 18), Color.BLACK)
	draw_rect(Rect2(0, H - 18, W, 18), Color.BLACK)
	if int(gt * 3.0) % 2 == 0:
		txt("SLOW MOTION", 316, 6, c_red, 1, 2)
	draw_rect(Rect2(246, 7, 4, 4), c_red)


func draw_track() -> void:
	if ddp_stage == 6 and ddp_cut >= 0.0:
		draw_belt_cut()
		return
	var t := ddp_t
	var gt := Time.get_ticks_msec() / 1000.0
	var dur: float = [1.1, 1.7, 3.4, 6.4][ddp_tier]
	var land := 1.0 + dur
	var jumping := ddp_stage == 6 and t >= 1.0 and t < land
	var u := clampf((t - 1.0) / dur, 0.0, 1.0)
	if ddp_stage == 6 and ddp_tier == 3 and u > 0.22 and u < 0.78:
		# all the way up
		draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.01, 0.05))
		for i in 70:
			draw_rect(Rect2(fposmod(i * 67.0, 320.0), fposmod(i * 41.0 + u * 60.0, 224.0), 1 if i % 4 != 0 else 2, 1), c_white)
		oval(Vector2(250, 60), 26.0, 26.0, Color(0.9, 0.9, 0.82))
		oval(Vector2(242, 54), 6.0, 5.0, Color(0.75, 0.75, 0.7))
		oval(Vector2(160, 330), 220.0, 130.0, Color(0.15, 0.4, 0.8))
		oval(Vector2(120, 300), 60.0, 40.0, Color(0.2, 0.6, 0.3))
		var su := (u - 0.22) / 0.56
		var sp := Vector2(lerpf(60.0, 230.0, su), 130.0 - sin(su * PI) * 50.0)
		draw_set_transform(sp, su * TAU, Vector2(2, 2))
		draw_texture_rect_region(tex_meph, Rect2(-32, -28, 64, 56), Rect2(7 * 64, 112, 64, 56))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		sparkles(sp + Vector2(0, 40), 2.0, gt, 40)
		txts("MEANWHILE, IN ORBIT", 160, 24, c_white, 1, 1)
		return
	# sky, stands, track
	draw_rect(Rect2(0, 0, W, H), Color(0.45, 0.7, 0.95))
	draw_rect(Rect2(0, 60, W, 70), Color(0.3, 0.32, 0.4))
	for r in 4:
		for i in 32:
			var hop := absf(sin(gt * (5.0 + (i % 4)) + i * 1.3 + r)) * (3.0 if ddp_stage == 5 or jumping else 1.0)
			var cc: Color = [Color(0.9, 0.3, 0.3), Color(0.3, 0.6, 0.9), Color(0.95, 0.85, 0.3), Color(0.4, 0.8, 0.5), Color(0.9, 0.6, 0.8)][(i * 3 + r) % 5]
			draw_rect(Rect2(i * 10 + (r % 2) * 5, 70 + r * 14 - roundf(hop), 6, 8), cc.darkened(0.2))
			draw_rect(Rect2(i * 10 + (r % 2) * 5 + 1, 66 + r * 14 - roundf(hop), 4, 4), Color(0.97, 0.82, 0.7))
	draw_rect(Rect2(0, 130, W, 10), Color(0.2, 0.5, 0.25))
	draw_rect(Rect2(0, 140, W, 84), Color(0.75, 0.32, 0.24))
	for i in 4:
		draw_rect(Rect2(0, 150 + i * 16, W, 1), Color(0.95, 0.9, 0.85))
	# the bar
	var bar_y := 58.0
	draw_rect(Rect2(182, bar_y - 4, 4, 180 - bar_y), c_dark)
	draw_rect(Rect2(183, bar_y - 3, 2, 178 - bar_y), Color(0.9, 0.9, 0.95))
	draw_rect(Rect2(170, bar_y, 30, 3), c_dark)
	draw_rect(Rect2(170, bar_y + 1, 30, 1), Color(1.0, 0.85, 0.2))
	# the crowd waiting on the far side
	if not ddp_hit:
		for i in 12:
			var px := 206.0 + (i % 6) * 17.0
			var py := 172.0 + (i / 6) * 12.0
			var look_up := jumping and u > 0.6
			spr(PERSON + i % 4, i % 2, 5 if look_up else (7 if int(gt * 5.0 + i) % 2 == 0 else 0), px, py, -1)
		if jumping and ddp_tier >= 2 and u > 0.45:
			oval(Vector2(248, 184), 10.0 + u * 34.0, 3.0 + u * 8.0, Color(0, 0, 0, 0.35))
	else:
		var pr: float = [26.0, 36.0, 50.0, 64.0][ddp_tier]
		oval(Vector2(248, 180), pr, pr * 0.22, Color(0.35, 0.02, 0.05))
		oval(Vector2(248, 180), pr * 0.8, pr * 0.16, Color(0.6, 0.03, 0.07))
	draw_gore_layer()
	# him
	var mp := Vector2(40, 184)
	var mfr := 0
	var rot := 0.0
	if ddp_stage == 5:
		mfr = [1, 0, 2, 0][int(gt * (6.0 + ddp_taps * 0.3)) % 4] if t >= 1.0 else 0
		mp.x += roundf(sin(gt * 40.0)) * minf(2.0, ddp_taps * 0.1)
	elif ddp_stage == 6:
		if t < 1.0:
			mp.x = lerpf(40.0, 150.0, t * t)
			mfr = [1, 0, 2, 0][int(t * 16.0) % 4]
		elif t < land:
			var apex: float = [70.0, 110.0, 330.0, 900.0][ddp_tier]
			var spins: float = [0.5, 1.0, 2.0, 3.0][ddp_tier]
			mp = Vector2(lerpf(150.0, 248.0, u), 184.0 - sin(u * PI) * apex)
			mfr = 7
			rot = -u * TAU * spins
			if ddp_tier >= 2 and u > 0.5:
				# coming back in like a comet
				fire_column(mp + Vector2(0, -60), 36.0, 80.0, gt)
				flame_row(mp + Vector2(0, -56), 50.0, 40.0, gt, 0.0)
		else:
			mp = Vector2(248, 184)
			mfr = 7 if int(gt * 6.0) % 2 == 0 else 0
	else:
		mp = Vector2(248, 184)
		mfr = 7 if int(gt * 6.0) % 2 == 0 else 0
	if rot != 0.0:
		draw_set_transform((mp + Vector2(0, -50)).round(), rot, Vector2(2, 2))
		draw_texture_rect_region(tex_meph, Rect2(-32, -28, 64, 56), Rect2(mfr * 64, 112, 64, 56))
	else:
		draw_set_transform(mp.round(), 0.0, Vector2(2, 2))
		draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(mfr * 64, 112, 64, 56))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	sparkles(mp, 2.0, gt, 30)
	if ddp_stage == 6 and ddp_hit:
		var since := t - land
		var peak: float = [0.25, 0.45, 0.7, 1.0][ddp_tier]
		var fl := peak * (1.0 - clampf(since / 0.5, 0.0, 1.0))
		if fl > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.95, 0.9, fl) if ddp_tier == 3 and since < 0.15 else Color(0.8, 0.0, 0.05, fl))
		if ddp_tier == 3 and since > 0.8:
			# it runs down the screen itself
			var cover := clampf((since - 0.8) / 2.4, 0.0, 1.0)
			for i in 32:
				var dh := roundf(cover * (150.0 + fposmod(i * 53.0, 90.0)))
				draw_rect(Rect2(i * 10, 0, 10, dh), Color(0.6, 0.02, 0.06))
				draw_rect(Rect2(i * 10 + 3, dh, 4, 6), Color(0.6, 0.02, 0.06))
	# the words
	if ddp_stage == 5:
		draw_rect(Rect2(0, 0, W, 40), Color(0.05, 0.05, 0.14, 0.85))
		if t < 1.0:
			txto("THE HIGH JUMP", 160, 6, c_yellow, 2, 1, c_dark)
			txt("GET READY...", 160, 26, c_white, 1, 1)
		else:
			if fmod(t, 0.3) < 0.2:
				txto("MASH SPACE!", 160, 4, c_red, 2, 1, c_dark)
			draw_rect(Rect2(60, 24, 200, 10), c_dark)
			draw_rect(Rect2(61, 25, roundf(198.0 * clampf(ddp_taps / 60.0, 0.0, 1.0)), 8), Color(1.0, 0.6, 0.1))
			txt("%d" % ddp_taps, 266, 25, c_white)
			txt("%.1f" % maxf(0.0, 6.0 - t), 54, 25, c_white, 1, 2)
		txt("POWER X%.1f" % ddp_power, 4, 44, c_yellow)
	elif ddp_stage == 7:
		draw_rect(Rect2(40, 34, 240, 92), c_dark)
		draw_rect(Rect2(42, 36, 236, 88), Color(0.1, 0.02, 0.06, 0.95))
		var sc := ddp_taps * ddp_power
		var rank: String = ["A HOP", "RESPECTABLE", "MAGNIFICENT", "LEGENDARY"][ddp_tier]
		txto(rank, 160, 42, c_yellow, 2, 1, c_dark)
		txto("%.1f M" % (2.0 + sc * 0.21), 160, 62, c_red, 3, 1, c_dark)
		txt("%d TAPS X POWER %.1f: SCORE %d" % [ddp_taps, ddp_power, int(sc)], 160, 92, c_white, 1, 1)
		if ddp_tier < 3:
			var nxt: int = [40, 100, 200][ddp_tier]
			txt("NEXT RANK AT %d" % nxt, 160, 103, c_grey, 1, 1)
		if fmod(t, 0.9) < 0.6 and t > 1.0:
			txts("CLICK TO CONTINUE", 160, 114, c_white, 1, 1)


# ------------------------------------------------------------------ after the shelter: the shrine
func start_barry() -> void:
	screen = SC_BARRY
	barry_t = 0.0
	armed = false


# Barry: red-brown hair, a medium beard, plaid, and a great deal to say about feelings.
func barry_pic(at: Vector2, sc: float, mood: int) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(sc, sc))
	var gold := Color(0.85, 0.66, 0.2)
	draw_rect(Rect2(-15, -19, 30, 38), c_dark)
	draw_rect(Rect2(-14, -18, 28, 36), gold)
	draw_rect(Rect2(-12, -16, 24, 32), [Color(0.98, 0.78, 0.82), Color(0.72, 0.86, 0.98), Color(0.82, 0.94, 0.78)][mood % 3])
	# plaid shoulders
	var red := Color(0.8, 0.14, 0.14)
	draw_rect(Rect2(-11, 6, 22, 10), red)
	draw_rect(Rect2(-12, 9, 24, 7), red)
	for i in 4:
		draw_rect(Rect2(-12, 8 + i * 3, 24, 1), Color(0.35, 0.05, 0.08))
	for i in 6:
		draw_rect(Rect2(-10 + i * 4, 6, 1, 10), Color(0.35, 0.05, 0.08))
		draw_rect(Rect2(-8 + i * 4, 6, 1, 10), Color(0.95, 0.5, 0.45, 0.6))
	draw_rect(Rect2(-2, 6, 4, 5), Color(0.95, 0.76, 0.62))
	# face
	var skin := Color(0.97, 0.8, 0.66)
	var hair := Color(0.58, 0.24, 0.1)
	var hair2 := Color(0.74, 0.34, 0.14)
	oval(Vector2(0, -3), 7.0, 8.0, skin)
	# the beard, kept medium and very well oiled
	oval(Vector2(0, 2), 7.0, 6.0, hair)
	draw_rect(Rect2(-7, -3, 2, 6), hair)
	draw_rect(Rect2(5, -3, 2, 6), hair)
	oval(Vector2(0, -1), 4.6, 3.0, skin)
	draw_rect(Rect2(-4, 0, 8, 2), hair2)
	draw_rect(Rect2(-2, 2, 4, 1), Color(0.75, 0.25, 0.3))
	for i in 4:
		draw_rect(Rect2(-5 + i * 3, 4 + (i % 2), 1, 2), hair2)
	# big swept hair, and a flower behind one ear
	oval(Vector2(0, -10), 8.0, 4.5, hair)
	oval(Vector2(3, -12), 5.0, 3.0, hair2)
	draw_rect(Rect2(-8, -9, 2, 5), hair)
	draw_rect(Rect2(6, -9, 2, 5), hair)
	draw_rect(Rect2(-9, -8, 3, 3), Color(1.0, 0.6, 0.8))
	draw_rect(Rect2(-8, -7, 1, 1), Color(1.0, 0.9, 0.3))
	# soft eyes, long lashes, rosy cheeks
	for sd in 2:
		var ex := -4.0 if sd == 0 else 2.0
		if mood == 1:
			draw_rect(Rect2(ex, -5, 3, 1), c_dark)
		else:
			draw_rect(Rect2(ex, -6, 2, 2), c_dark)
			draw_rect(Rect2(ex, -6, 1, 1), c_white)
		draw_rect(Rect2(ex - 1, -8, 4, 1), hair)
		draw_rect(Rect2(ex - 1 + sd * 3, -7, 1, 1), c_dark)
		draw_rect(Rect2(ex - 1 + sd * 2, -3, 2, 1), Color(1.0, 0.6, 0.6))
	if mood == 2:
		# this one is mid-share
		draw_rect(Rect2(4, -4, 1, 3), Color(0.5, 0.75, 1.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func plaque(s0: String, x: float, y: float, a: float) -> void:
	if a <= 0.0:
		return
	var w := s0.length() * 6 + 7
	var pop := roundf((1.0 - minf(1.0, a)) * 5.0)
	draw_rect(Rect2(x - w / 2.0, y - 2 - pop, w, 12), c_dark)
	draw_rect(Rect2(x - w / 2.0 + 1, y - 1 - pop, w - 2, 10), Color(0.93, 0.87, 0.7))
	txt(s0, x, y + 1 - pop, Color(0.4, 0.08, 0.1), 1, 1)


func draw_barry_scene() -> void:
	var t := maxf(0.0, barry_t - 3.0)
	if t < 7.6:
		# the shrine
		draw_hell(1.0, t)
		draw_rect(Rect2(0, 176, W, 48), Color(0.17, 0.07, 0.1))
		draw_rect(Rect2(0, 176, W, 2), Color(0.4, 0.15, 0.14))
		var stone := Color(0.2, 0.13, 0.18)
		var stone2 := Color(0.3, 0.2, 0.25)
		# the back wall of it, horned
		draw_colored_polygon(PackedVector2Array([Vector2(84, 176), Vector2(84, 46), Vector2(104, 26), Vector2(216, 26), Vector2(236, 46), Vector2(236, 176)]), stone)
		draw_colored_polygon(PackedVector2Array([Vector2(88, 40), Vector2(70, 8), Vector2(100, 28)]), Color(0.9, 0.85, 0.7))
		draw_colored_polygon(PackedVector2Array([Vector2(232, 40), Vector2(250, 8), Vector2(220, 28)]), Color(0.9, 0.85, 0.7))
		draw_rect(Rect2(84, 46, 3, 130), stone2)
		txto("BARRY", 160, 31, Color(1.0, 0.85, 0.3), 2, 1, c_dark)
		# a pentagram behind the big picture, hearts worked into it
		for i in 5:
			var a0 := -PI / 2.0 + i * TAU / 5.0
			var a1 := -PI / 2.0 + ((i + 2) % 5) * TAU / 5.0
			draw_line(Vector2(160, 92) + Vector2.from_angle(a0) * 44.0, Vector2(160, 92) + Vector2.from_angle(a1) * 44.0, Color(0.7, 0.05, 0.1), 2.0)
		barry_pic(Vector2(160, 92), 2.0, 0)
		barry_pic(Vector2(108, 108), 1.0, 1)
		barry_pic(Vector2(212, 108), 1.0, 2)
		# altar, candles, skulls, offerings
		draw_rect(Rect2(74, 140, 172, 38), c_dark)
		draw_rect(Rect2(76, 142, 168, 36), stone2)
		draw_rect(Rect2(76, 142, 168, 4), Color(0.45, 0.1, 0.14))
		for i in 6:
			var cx := 86.0 + i * 29.5
			var ch := 10.0 + (i % 3) * 4.0
			draw_rect(Rect2(cx, 142 - ch, 4, ch), Color(0.9, 0.86, 0.75) if i % 2 == 0 else Color(0.5, 0.06, 0.1))
			var fh := 4.0 + roundf(absf(sin(t * 10.0 + i * 1.7)) * 3.0)
			draw_rect(Rect2(cx, 142 - ch - fh, 4, fh), Color(1.0, 0.5, 0.1))
			draw_rect(Rect2(cx + 1, 142 - ch - fh + 2, 2, fh - 2), Color(1.0, 0.9, 0.4))
		fx(10, 100, 141)
		fx(10, 222, 141)
		# offerings: an axe, beard oil, a journal
		draw_rect(Rect2(128, 150, 2, 20), Color(0.5, 0.32, 0.2))
		draw_rect(Rect2(124, 150, 8, 6), Color(0.7, 0.72, 0.8))
		draw_rect(Rect2(152, 158, 6, 12), Color(0.85, 0.6, 0.2))
		draw_rect(Rect2(153, 155, 4, 3), c_dark)
		draw_rect(Rect2(176, 160, 14, 10), Color(0.8, 0.3, 0.5))
		draw_rect(Rect2(178, 163, 10, 1), c_white)
		draw_rect(Rect2(178, 166, 7, 1), c_white)
		# him, arms up, bowing and rising
		var bow := absf(sin(t * 2.2))
		var mfr := 7 if bow > 0.5 else 0
		draw_set_transform(Vector2(160, 200.0 - bow * 4.0), 0.0, Vector2(2, 2))
		draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(mfr * 64, 112, 64, 56), Color(0.75, 0.7, 0.75))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# the words of wisdom, one after another
		var words := [
			["ALWAYS TALK ABOUT YOUR FEELINGS", 160.0, 184.0],
			["IT IS OKAY TO CRY", 58.0, 56.0],
			["HAVE YOU JOURNALED TODAY?", 238.0, 131.0],
			["HUG IT OUT", 280.0, 56.0],
			["BEARD OIL IS SELF CARE", 74.0, 131.0],
			["NAME THE EMOTION", 54.0, 94.0],
			["I HEAR YOU", 282.0, 94.0],
			["FEELINGS FIRST. LUMBER SECOND.", 160.0, 197.0],
		]
		for i in words.size():
			plaque(words[i][0], words[i][1], words[i][2], (t - 1.0 - i * 0.6) / 0.15)
		for i in 6:
			# it is that sort of devotion
			var ph := fposmod(t * 0.35 + i * 0.17, 1.0)
			var hp := Vector2(110.0 + i * 20.0 + sin(t * 2.0 + i) * 5.0, 200.0 - ph * 70.0)
			draw_rect(Rect2(hp.x - 2, hp.y - 1, 2, 2), Color(1.0, 0.4, 0.6, 1.0 - ph))
			draw_rect(Rect2(hp.x + 1, hp.y - 1, 2, 2), Color(1.0, 0.4, 0.6, 1.0 - ph))
			draw_rect(Rect2(hp.x - 1, hp.y + 1, 3, 1), Color(1.0, 0.4, 0.6, 1.0 - ph))
			draw_rect(Rect2(hp.x, hp.y + 2, 1, 1), Color(1.0, 0.4, 0.6, 1.0 - ph))
		var cut := clampf((t - 7.3) / 0.3, 0.0, 1.0)
		if cut > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, cut))
	else:
		# his face, and one tear
		var u := t - 7.6
		draw_rect(Rect2(0, 0, W, H), Color(0.09, 0.01, 0.03))
		for i in 8:
			draw_rect(Rect2(0, 150 + i * 8, W, 8), Color(0.5, 0.1, 0.05, 0.05 * i))
		var c := Vector2(150, 156)
		draw_set_transform(c, 0.0, Vector2(6, 6))
		draw_texture_rect_region(tex_meph, Rect2(-19, -22, 38, 30), Rect2(8, 122, 38, 30))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# brows lifted in the middle: he is having a feeling
		draw_rect(Rect2(c.x - 6, c.y - 66, 12, 6), Color(0.83, 0.16, 0.16))
		draw_rect(Rect2(c.x + 18, c.y - 66, 12, 6), Color(0.83, 0.16, 0.16))
		if u >= 0.6:
			# the thought
			var pa := minf(1.0, (u - 0.6) / 0.2)
			oval(Vector2(236, 84), 6.0 * pa, 5.0 * pa, c_white)
			oval(Vector2(250, 68), 9.0 * pa, 7.0 * pa, c_white)
			oval(Vector2(256, 40), 60.0 * pa, 22.0 * pa, c_dark)
			oval(Vector2(256, 40), 58.0 * pa, 20.0 * pa, c_white)
			if pa >= 1.0:
				var shown := mini(8, int((u - 0.8) / 0.12))
				txt("BARRY...".substr(0, shown), 256 - 47, 34, c_dark, 2, 0)
		if u >= 1.4:
			# a single tear, taking its time
			var tu := clampf((u - 1.4) / 2.6, 0.0, 1.0)
			var tp := Vector2(c.x + 24.0 + sin(tu * 3.0) * 2.0, c.y - 40.0 + tu * 62.0)
			draw_rect(Rect2(c.x + 24.0, c.y - 40.0, 3, roundf(tu * 62.0)), Color(0.55, 0.8, 1.0, 0.35))
			draw_rect(Rect2(tp.x - 1, tp.y, 6, 8), Color(0.35, 0.6, 0.95))
			draw_rect(Rect2(tp.x, tp.y - 3, 4, 4), Color(0.55, 0.8, 1.0))
			draw_rect(Rect2(tp.x, tp.y + 1, 2, 2), c_white)
		if u > 4.9 and fmod(u, 0.9) < 0.6:
			txts("CLICK TO CONTINUE", 160, 196, c_grey, 1, 1)
		var fin := clampf(u / 0.3, 0.0, 1.0)
		if fin < 1.0:
			draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 1.0 - fin))
	draw_rect(Rect2(0, 0, W, 14), Color.BLACK)
	draw_rect(Rect2(0, H - 14, W, 14), Color.BLACK)


# ------------------------------------------------------------------ Ctrl+T O P: he has an idea
func start_top() -> void:
	screen = SC_TOP
	top_time = 0.0
	meph_on = true
	sfx("rumble")


func top_update(dt: float) -> void:
	var was := top_time
	top_time += dt
	if was < 1.3 and top_time >= 1.3:
		sfx("select")
		sfx("shing")
	if was < 2.6 and top_time >= 2.6:
		sfx("order")
	if top_time >= 6.4:
		start_shelter()


func draw_top() -> void:
	var t := top_time
	if t < 2.6:
		# 1. his face. Nothing ... then something.
		draw_rect(Rect2(0, 0, W, H), Color(0.09, 0.01, 0.03))
		var idea := t >= 1.3
		if idea:
			rays(Vector2(160, 110), Color(0.4, 0.1, 0.05), t)
		var c := Vector2(160, 150) + (Vector2(0, -roundf(maxf(0.0, 1.0 - (t - 1.3) / 0.15) * 6.0)) if idea else Vector2.ZERO)
		draw_set_transform(c, 0.0, Vector2(6, 6))
		draw_texture_rect_region(tex_meph, Rect2(-19, -22, 38, 30), Rect2((7 if idea else 0) * 64 + 8, 112 + (10 if not idea else 9), 38, 30))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not idea:
			for i in int(clampf(t / 0.35, 0.0, 3.0)):
				draw_rect(Rect2(232 + i * 12, 40, 6, 6), c_white)
		else:
			# the bulb
			var pop := minf(1.0, (t - 1.3) / 0.12)
			oval(Vector2(250, 34), 13.0 * pop, 15.0 * pop, c_dark)
			oval(Vector2(250, 34), 11.0 * pop, 13.0 * pop, Color(1.0, 0.92, 0.35))
			oval(Vector2(247, 30), 4.0 * pop, 5.0 * pop, Color(1.0, 1.0, 0.85))
			draw_rect(Rect2(245, 46, 10, 7), Color(0.6, 0.62, 0.7))
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0 + t)
				draw_line(Vector2(250, 34) + d * 19.0, Vector2(250, 34) + d * 26.0, Color(1.0, 0.92, 0.35), 2.0)
	else:
		# 2. the place he has in mind, and in he goes
		var u := t - 2.6
		draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.1, 0.24))
		draw_rect(Rect2(0, 172, W, 52), Color(0.78, 0.84, 0.95))
		draw_rect(Rect2(0, 172, W, 2), Color(0.55, 0.64, 0.85))
		# the shelter
		draw_rect(Rect2(98, 58, 204, 116), c_dark)
		draw_rect(Rect2(100, 60, 200, 114), Color(0.5, 0.27, 0.22))
		for i in 11:
			draw_rect(Rect2(100, 60 + i * 10, 200, 1), Color(0.4, 0.2, 0.17))
		draw_rect(Rect2(94, 50, 212, 10), c_dark)
		draw_rect(Rect2(95, 49, 210, 8), Color(0.9, 0.94, 1.0))
		draw_rect(Rect2(150, 68, 100, 20), c_dark)
		draw_rect(Rect2(152, 70, 96, 16), Color(0.92, 0.88, 0.7))
		txt("SHELTER", 200, 74, c_dark, 2, 1)
		for i in 2:
			var wx := 112.0 + i * 136.0
			draw_rect(Rect2(wx, 100, 40, 34), c_dark)
			draw_rect(Rect2(wx + 2, 102, 36, 30), Color(1.0, 0.86, 0.45))
			draw_rect(Rect2(wx + 19, 102, 2, 30), c_dark)
			for j in 3:
				# shapes moving about inside
				var hx := wx + 6.0 + fposmod(j * 13.0 + sin(t * 0.8 + j * 2.0 + i) * 8.0, 26.0)
				draw_rect(Rect2(hx, 118, 7, 14), Color(0.35, 0.22, 0.12))
				draw_rect(Rect2(hx + 1, 112, 5, 6), Color(0.35, 0.22, 0.12))
		draw_rect(Rect2(184, 122, 32, 52), c_dark)
		var open := clampf((u - 2.2) / 0.3, 0.0, 1.0) * (1.0 - clampf((u - 3.3) / 0.2, 0.0, 1.0))
		draw_rect(Rect2(186, 124, 28, 50), Color(0.45, 0.28, 0.18).lerp(Color(1.0, 0.86, 0.45), open))
		draw_rect(Rect2(209, 148, 2, 3), Color(0.95, 0.8, 0.3))
		for i in 40:
			var ph := fposmod(t * (0.25 + (i % 4) * 0.06) + i * 0.137, 1.0)
			draw_rect(Rect2(fposmod(i * 53.0 + sin(t + i) * 6.0, 320.0), ph * 180.0, 1, 1), c_white)
		# he walks up with the squad behind him, and goes in first
		var walk := clampf(u / 2.6, 0.0, 1.0)
		var ks := squad_kids()
		for j in range(team_n - 1, -1, -1):
			var kx := lerpf(-70.0 - j * 24.0, 150.0 - j * 22.0, walk)
			var gone := clampf((u - 3.0 - j * 0.12) / 0.2, 0.0, 1.0)
			if gone < 1.0:
				big(tex_kids, Rect2([1, 0, 2, 0][int(t * 9.0 + j) % 4] * 32 if walk < 1.0 else 0, crow(ks[j]) * 2 * 32, 32, 32), Vector2(kx + gone * 40.0, 176), Vector2(16, 29), 2.0)
		var mx := lerpf(-20.0, 196.0, walk)
		if u < 2.9:
			var mfr: int = [1, 0, 2, 0][int(t * 7.0) % 4] if walk < 1.0 else 0
			big(tex_meph, Rect2(mfr * 64, 0, 64, 56), Vector2(mx, 176), Vector2(26, 52), 2.0)
			sword_fire(Vector2(mx, 176), mfr, 1.0, 2.0)
		var out := clampf((t - 6.0) / 0.4, 0.0, 1.0)
		if out > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, out))
	draw_rect(Rect2(0, 0, W, 14), Color.BLACK)
	draw_rect(Rect2(0, H - 14, W, 14), Color.BLACK)


func squad_kids() -> Array:
	return custom if squad == 3 else SQUADS[squad]["kids"]


# The Squire's snow sword: a short swipe that thumps anyone standing in it.
func knight_slash(k: Kid) -> void:
	sh_alarm()
	var dir := (k.aim - k.pos).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(k.face, 0)
	k.swing = dir
	k.cd = float(CLS[KNIGHT]["cd"])
	k.since_throw = 0.0
	sfx("throw")
	for o in kids:
		if o.team == k.team or not up(o) or o.st == S_CHEER:
			continue
		var to := o.pos - k.pos
		var l := to.length()
		if l <= 21.0 and (l < 6.0 or dir.dot(to / l) > 0.15):
			var b := Ball.new()
			b.a = k.pos
			b.b = k.pos + (to if l > 0.5 else dir)
			b.cls = KNIGHT
			b.team = k.team
			hit(o, b, int(CLS[KNIGHT]["dmg"]))
			snow_plume(o.pos, to / l if l > 0.5 else dir)
	if pet != null and pet.st == 0 and pet.pos.distance_to(k.pos) <= 20.0 and dir.dot((pet.pos - k.pos).normalized()) > 0.15:
		pet.st = 1
		pet.st_t = 0.0
		sfx("woof" if pet.kind == 1 else "meow")


# The snow sword bursts on whoever it lands on.
func snow_plume(w: Vector2, dir: Vector2) -> void:
	if sim:
		return
	var sp := proj(w)
	var sd := xf.basis_xform(dir).normalized()
	for i in 34:
		var q := Part.new()
		q.p = sp + Vector2(randf_range(-3, 3), randf_range(-2, 2))
		q.v = (sd * randf_range(10.0, 60.0) + Vector2.from_angle(randf() * TAU) * randf_range(4.0, 30.0)) * Vector2(1.0, 0.55)
		q.z = randf_range(6.0, 14.0)
		q.vz = randf_range(30.0, 110.0)
		q.life = randf_range(0.5, 1.1)
		q.s = 3 if randf() < 0.2 else (2 if randf() < 0.5 else 1)
		q.col = Color(1, 1, 1) if randf() < 0.65 else Color(0.78, 0.88, 1.0)
		parts.append(q)


func reach(k: Kid) -> float:
	return 1.2 if k.rage else 1.0


func meph_slash(k: Kid) -> void:
	sh_alarm()
	var dir := (k.aim - k.pos).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(k.face, 0)
	k.swing = dir
	k.cd = float(CLS[MEPH]["cd"])
	k.since_throw = 0.0
	sfx("slash")
	var hits := 0
	for o in kids:
		# any frozen snowman is fair game, friend or foe; standing teammates are safe
		if o == k or o.st == S_CHEER or not (o.st == S_DOWN or (o.team != k.team and up(o))):
			continue
		var to := o.pos - k.pos
		var l := to.length()
		if l <= 28.0 * reach(k) and (l < 7.0 or dir.dot(to / l) > 0.2):
			slay(o, dir)
			hits += 1
	for sn: Dictionary in snakes:
		if sn["dead"]:
			continue
		var st0: Vector2 = sn["p"] - k.pos
		var sl := st0.length()
		if sl <= 28.0 * reach(k) and (sl < 7.0 or dir.dot(st0 / sl) > 0.2):
			sn["dead"] = true
			tally("snake")
			tally("meph")
			tally("m_sword")
			sfx("sss")
			say(sn["p"], "SSS!", c_green)
			splatter(proj(sn["p"]), xf.basis_xform(dir).normalized())
			hits += 1
	if pet != null and pet.st != 3:
		# nothing is safe from him
		var pt := pet.pos - k.pos
		var pl := pt.length()
		if pl <= 28.0 * reach(k) and (pl < 7.0 or dir.dot(pt / pl) > 0.2):
			pet.st = 3
			pet.st_t = 0.0
			sfx("arf" if pet.kind == 1 else "mew")
			say(pet.pos, "ARF!" if pet.kind == 1 else "MEW!", c_red)
			splatter(proj(pet.pos), xf.basis_xform(dir).normalized())
			hits += 1
	if hits > 0:
		k.misses = 0
		return
	k.misses += 1
	if k.misses >= 3 and not k.rage:
		enrage(k)


# Three whiffs in a row: he loses his temper for 30 seconds. Play carries on.
func enrage(k: Kid) -> void:
	k.rage = true
	k.rage_t = 30.0
	k.misses = 0
	rage_fx_t = 0.0
	shake_t = 0.5
	shake_amp = 2.0
	sfx("meph")
	say(k.pos + Vector2(0, -10), "ENRAGED!", c_red)
	for i in 12:
		fires.append({"p": k.pos + Vector2.from_angle(TAU * i / 12.0) * 10.0, "t": 0.0})


# One swing and they are out for good; the splatter flies the way the blade went.
func slay(o: Kid, dir: Vector2) -> void:
	var was_snow := o.st == S_DOWN
	tally_kid(o, was_snow)
	tally("meph")
	tally("m_sword")
	o.hp = 0
	o.revives = 0
	o.st = S_OUT
	o.slain = true
	o.has_goal = false
	say(o.pos, "SLAIN!", c_red)
	if sim or screen != SC_BATTLE:
		splatter(proj(o.pos), xf.basis_xform(dir).normalized())
		return
	# now and then the camera cuts in for the kill
	var kind := -1
	if force_slay >= 0:
		kind = force_slay
	elif not autoplay:
		# 28% of sword kills overall, split evenly between the three
		if adm_cine == 1 or (adm_cine == 0 and randf() < (0.1 if shelter else 0.28)):
			kind = [0, 1, 2, 4, 5, 6, 7][randi() % 7]
	if force_slay < 0 and was_snow and not autoplay:
		# cutting down the very last snowman always gets its own scene
		var left := 0
		for q in kids:
			if q.team == o.team and (up(q) or q.st == S_DOWN):
				left += 1
		if left == 0:
			kind = 3
	if kind >= 0:
		tally("fin")
	if kind != 4 and kind != 6:
		splatter(proj(o.pos), xf.basis_xform(dir).normalized())
	else:
		# sent below: nothing is left up here but what comes back
		o.gone = true
	if kind >= 0:
		slay_kind = kind
		slay_t = 0.0
		slay_step = 0
		slay_word = 0
		slay_victim = o
		slay_dir = dir
		cparts.clear()
		cstains.clear()
		armed = false
		screen = SC_SLAY


# screen-space red spray that lands and stains
func splatter(sp: Vector2, sd: Vector2) -> void:
	if sim:
		return
	for i in 110:
		var q := Part.new()
		q.p = sp + Vector2(randf_range(-4, 4), randf_range(-3, 3))
		q.z = randf_range(4.0, 18.0)
		q.v = sd.rotated(randf_range(-0.75, 0.75)) * randf_range(20.0, 190.0)
		if i % 5 == 0:
			q.v = Vector2.from_angle(randf() * TAU) * randf_range(10.0, 60.0)
		q.vz = randf_range(10.0, 75.0)
		q.life = 1.5
		q.s = randi_range(1, 3)
		q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
		q.stain = true
		parts.append(q)
	for i in 46:
		add_stain(sp + sd * randf_range(-3.0, 22.0) + Vector2(randf_range(-8, 8), randf_range(-5, 5)), randi_range(2, 6))


func update_parts(dt: float) -> void:
	var live := screen == SC_BATTLE
	var i := parts.size() - 1
	while i >= 0:
		var p := parts[i]
		p.life -= dt
		p.p += p.v * dt
		p.z += p.vz * dt
		if p.ash:
			# light stuff: thrown up, then a long slow drift down
			p.vz = maxf(p.vz - 95.0 * dt, -13.0 - 9.0 * absf(sin(p.col.r * 40.0)))
			p.v *= exp(-1.3 * dt)
			p.p.x += sin(p.life * 3.0 + p.col.r * 50.0) * 5.0 * dt
			if p.z < 0.0:
				add_ash(p.p, p.s + (1 if randf() < 0.5 else 0))
				parts.remove_at(i)
			i -= 1
			continue
		p.vz -= 220.0 * dt
		if live and p.stain and blood_lands(p):
			parts.remove_at(i)
		elif p.life <= 0.0 or p.z < 0.0:
			if p.stain:
				add_stain(p.p, p.s + (1 if randf() < 0.3 else 0))
			parts.remove_at(i)
		i -= 1


# Spray that meets a barrier or a body stays on it.
func blood_lands(p: Part) -> bool:
	var w := unproj(p.p)
	for d: Dictionary in wall_pieces:
		var r: Rect2 = d["r"]
		if p.z <= float(d["h"]) + 1.0 and r.grow(0.5).has_point(w):
			if not d.has("st"):
				d["st"] = []
			var st: Array = d["st"]
			if st.size() < 45:
				st.append([Vector2(roundf(p.p.x), roundf(p.p.y - p.z)), p.s, randf() < 0.35, randi_range(0, 4)])
			return true
	for k in kids:
		if not up(k):
			continue
		var ks := proj(k.pos)
		var big_one := k.cls == MEPH
		var hw := 8.0 if big_one else 4.0
		var ht := 38.0 if big_one else 19.0
		if absf(p.p.x - ks.x) <= hw and absf(p.p.y - ks.y) <= 4.0 and p.z >= 3.0 and p.z <= ht:
			if k.gore.size() < (34 if big_one else 16):
				k.gore.append([(p.p.x - ks.x) * k.face, -p.z, mini(p.s, 2), randf() < 0.35])
			return true
	return false


func draw_gore(k: Kid, ks: Vector2) -> void:
	if not up(k):
		return
	for g: Array in k.gore:
		var gs: int = g[2]
		draw_rect(Rect2(roundf(ks.x + float(g[0]) * k.face - gs * 0.5), roundf(ks.y + float(g[1])), gs, gs), Color(0.52, 0.02, 0.08) if g[3] else Color(0.8, 0.05, 0.1))


# Walk through a real pool of it and you track it: eight prints, each fainter.
func blood_steps(k: Kid, dt: float) -> void:
	if sim or not up(k) or not k.moving:
		return
	k.bstep -= dt
	if k.bstep > 0.0:
		return
	k.bstep = 0.15
	var ks := proj(k.pos)
	var n := 0
	for stn: Array in stains:
		if int(stn[1]) >= 3 and stn.size() < 4:
			var d: Vector2 = stn[0] - ks
			if absf(d.x) <= 5.0 and absf(d.y) <= 3.0:
				n += 1
				if n >= 4:
					break
	if n >= 4:
		k.bloody = 8
		return
	if k.bloody > 0:
		k.bfoot = not k.bfoot
		var side := Vector2(2.0 if k.bfoot else -2.0, 0.0 if k.bfoot else 1.0)
		stains.append([(ks + side).round(), 3, false, k.bloody / 8.0])
		if stains.size() > 2200:
			stains.pop_front()
		k.bloody -= 1





# ------------------------------------------------------------------ slay cinematics
func slay_len() -> float:
	return [4.5, 4.4, 5.6, 4.8, 7.6, 8.8, 5.6, 7.0][slay_kind]


func blood_burst(c: Vector2, n: int, fountain: bool) -> void:
	for i in n:
		var q := Part.new()
		if fountain:
			q.p = c + Vector2(randf_range(-62, 62), randf_range(-3, 3))
			q.v = Vector2.from_angle(-PI / 2.0 + randf_range(-1.25, 1.25)) * randf_range(90.0, 380.0)
		else:
			q.p = c + Vector2(randf_range(-8, 8), randf_range(-10, 10))
			q.v = Vector2.from_angle(randf() * TAU) * randf_range(50.0, 340.0) + Vector2(0, -70)
		q.life = randf_range(0.8, 1.7)
		q.s = randi_range(2, 4)
		q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
		cparts.append(q)


func slay_update(dt: float) -> void:
	slay_t += dt
	var i := cparts.size() - 1
	while i >= 0:
		var q := cparts[i]
		q.p += q.v * dt
		q.v.y += 330.0 * dt
		q.life -= dt
		if q.life <= 0.0 or q.p.y > H + 4.0 or q.p.x < -4.0 or q.p.x > W + 4.0:
			if q.life <= 0.0 and randf() < (0.1 if q.z > 0.0 else 0.75):
				cstains.append([q.p.round(), q.s + (0 if q.z > 0.0 else randi_range(1, 4)), randf() < 0.35])
			cparts.remove_at(i)
		i -= 1
	var t := slay_t
	if slay_kind == 0:
		while slay_word < 3 and t >= 0.15 + slay_word * 0.3:
			sfx(["oh", "my", "god"][slay_word])
			slay_word += 1
		if slay_step == 0:
			slay_step = 1
		if slay_step == 1 and t >= 2.9:
			slay_step = 2
			sfx("shing")
			shake_t = 0.2
			shake_amp = 3.0
		if slay_step == 2 and t >= 3.25:
			slay_step = 3
			sfx("slash")
			shake_t = 0.6
			shake_amp = 4.0
			blood_burst(Vector2(228, 128), 300, false)
	elif slay_kind == 1:
		if slay_step == 0:
			slay_step = 1
			sfx("rumble")
		if slay_step == 1 and t >= 1.0:
			slay_step = 2
			sfx("gasp")
		if slay_step == 2 and t >= 2.75:
			slay_step = 3
			sfx("shing")
			shake_t = 0.25
			shake_amp = 4.0
		if slay_step == 3 and t >= 2.95:
			slay_step = 4
			sfx("slash")
			shake_t = 0.7
			shake_amp = 4.0
			blood_burst(Vector2(160, 156), 340, true)
	if slay_kind == 2:
		if slay_step == 0 and t >= 0.3:
			slay_step = 1
			sfx("gasp")
		if slay_step == 1 and t >= 1.9:
			slay_step = 2
			sfx("slash")
			sfx("shing")
			shake_t = 0.6
			shake_amp = 4.0
			blood_burst(Vector2(160, 80), 150, false)
		if slay_step == 2 and t >= 2.35:
			slay_step = 3
			sfx("laugh")
		if t >= 1.9 and t < 3.5:
			# it pours straight down over him
			for j in 7:
				var q := Part.new()
				q.p = Vector2(160.0 + randf_range(-11, 11), 85.0 + randf_range(-3, 3))
				q.v = Vector2(randf_range(-30, 30), randf_range(10, 90))
				q.life = randf_range(0.35, 0.95)
				q.s = randi_range(2, 3)
				q.z = 1.0  # marks the pour: mostly runs off him
				q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
				cparts.append(q)
	if slay_kind == 3:
		if slay_step == 0 and t >= 0.9:
			slay_step = 1
			sfx("shing")
			sfx("slash")
			shake_t = 0.4
			shake_amp = 4.0
		if slay_step == 1 and t >= 1.3:
			slay_step = 2
			blood_burst(Vector2(206, 138), 90, false)
		if slay_step == 2 and t >= 2.9:
			slay_step = 3
			sfx("laugh")
		if t >= 1.3 and t < 3.6:
			# a fountain straight up out of the bottom half
			var force := 1.0 - 0.5 * clampf((t - 2.6) / 1.0, 0.0, 1.0)
			for j in 8:
				var q := Part.new()
				q.p = Vector2(206.0 + randf_range(-14, 14), 138.0 + randf_range(-2, 2))
				q.v = Vector2(randf_range(-55, 55), -randf_range(170, 340) * force)
				q.life = randf_range(0.8, 1.6)
				q.s = randi_range(2, 4)
				q.z = 1.0
				q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
				cparts.append(q)
	if slay_kind == 4:
		if slay_step == 0 and t >= 0.35:
			slay_step = 1
			sfx("fire")
			shake_t = 0.2
			shake_amp = 2.0
		if slay_step == 1 and t >= 1.0:
			slay_step = 2
			sfx("cheer")
		if slay_step == 2 and t >= 3.1:
			slay_step = 3
			sfx("gasp")
		if slay_step == 3 and t >= 5.0:
			slay_step = 4
			sfx("rumble")
		if slay_step == 4 and t >= 5.8:
			slay_step = 5
			sfx("fire")
			sfx("cheer")
			shake_t = 1.1
			shake_amp = 4.0
		if slay_step == 5 and t >= 6.5:
			slay_step = 6
			sfx("laugh")
	if slay_kind == 5:
		if slay_step == 0 and t >= 0.9:
			slay_step = 1
			sfx("dice")
		if slay_step == 1 and t >= 2.0:
			slay_step = 2
			sfx("hit")
		if slay_step == 2 and t >= 3.5:
			slay_step = 3
			sfx("shing")
			sfx("demon")
			shake_t = 0.4
			shake_amp = 3.0
		if slay_step == 3 and t >= 4.4:
			slay_step = 4
			sfx("gasp")
		if slay_step == 4 and t >= 6.0:
			slay_step = 5
			sfx("sss")
		if slay_step == 5 and t >= 6.2:
			slay_step = 6
			sfx("slash")
			sfx("sss")
			shake_t = 0.7
			shake_amp = 4.0
			blood_burst(Vector2(134, 108), 190, false)
			blood_burst(Vector2(186, 108), 190, false)
		if slay_step == 6 and t >= 7.3:
			slay_step = 7
			sfx("laugh")
			cparts.clear()
			cstains.clear()
	if slay_kind == 7:
		if slay_step == 0 and t >= 0.7:
			slay_step = 1
			sfx("throw")
			sfx("shing")
		if slay_step == 1 and t >= 0.95:
			slay_step = 2
			sfx("slash")
			shake_t = 0.3
			shake_amp = 3.0
			blood_burst(Vector2(242, 132), 60, false)
		if slay_step == 2 and t >= 1.2:
			slay_step = 3
			sfx("get")
		if slay_step == 3 and t >= 1.5:
			slay_step = 4
			sfx("over")
		if slay_step == 4 and t >= 1.9:
			slay_step = 5
			sfx("here")
		if slay_step == 5 and t >= 3.3:
			slay_step = 6
			sfx("slash")
			sfx("gasp")
			shake_t = 0.4
			shake_amp = 4.0
			blood_burst(Vector2(140, 130), 170, false)
		if slay_step == 6 and t >= 3.9:
			slay_step = 7
			sfx("shing")
			shake_t = 0.3
			shake_amp = 3.0
			blood_burst(Vector2(132, 118), 130, false)
		if slay_step >= 7 and slay_step < 12 and t >= 4.0 + (slay_step - 7) * 0.62:
			slay_step += 1
			sfx("beat")
			if slay_step == 9:
				sfx("laugh")
		if t >= 3.9 and t < 6.6 and randf() < 0.6:
			# it is still dripping
			var q := Part.new()
			q.p = Vector2(107.0 + randf_range(-5, 5), 80.0)
			q.v = Vector2(randf_range(-12, 12), randf_range(20, 60))
			q.life = randf_range(0.4, 0.9)
			q.s = 2
			q.z = 1.0
			q.col = Color(0.85, 0.06, 0.1) if randf() < 0.6 else Color(0.6, 0.02, 0.08)
			cparts.append(q)
	if slay_kind == 6:
		if slay_step == 0 and t >= 1.0:
			slay_step = 1
			sfx("ha")
		if slay_step == 1 and t >= 1.45:
			slay_step = 2
			sfx("dou")
		if slay_step == 2 and t >= 2.0:
			slay_step = 3
			sfx("ken")
			sfx("fire")
			shake_t = 0.2
			shake_amp = 2.0
		if slay_step == 3 and t >= 2.6:
			slay_step = 4
			sfx("fire")
			sfx("hit")
			shake_t = 0.7
			shake_amp = 4.0
		if slay_step == 4 and t >= 4.5:
			slay_step = 5
			sfx("laugh")
	if t >= slay_len():
		screen = SC_BATTLE
		if slay_kind == 5 and slay_victim != null:
			# the two snakes stay
			for j in 2:
				add_snake(slay_victim.pos + Vector2(-5.0 + j * 10.0, 2.0))
		if slay_kind == 4 or slay_kind == 6:
			if slay_victim != null:
				ash_puff(slay_victim.pos)
		elif slay_victim != null:
			var sp := proj(slay_victim.pos)
			if slay_kind == 7:
				# every direction at once
				for j in 8:
					splatter(sp, Vector2.from_angle(j * TAU / 8.0 + 0.3))
			splatter(sp, xf.basis_xform(slay_dir).normalized())
			for j in 40:
				add_stain(sp + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 26.0) * Vector2(1, 0.6), randi_range(2, 5))


func add_snake(w: Vector2) -> void:
	if snakes.size() >= 10:
		snakes.pop_front()
	var p := clamp_field(w)
	snakes.append({"p": p, "goal": p, "dir": Vector2.from_angle(randf() * TAU), "t": randf() * 9.0, "wait": randf_range(0.1, 0.6), "dead": false})


func snakes_update(dt: float) -> void:
	for sn: Dictionary in snakes:
		if sn["dead"]:
			continue
		var p: Vector2 = sn["p"]
		var to: Vector2 = sn["goal"] - p
		if to.length() < 3.0:
			sn["wait"] = float(sn["wait"]) - dt
			if float(sn["wait"]) <= 0.0:
				var g := clamp_field(p + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 70.0))
				sn["goal"] = p if in_wall(g) else g
				sn["wait"] = randf_range(0.2, 1.4)
		else:
			var step := to.normalized() * 24.0 * dt
			if in_wall(p + step):
				sn["goal"] = p
			else:
				sn["p"] = p + step
				sn["dir"] = (sn["dir"] as Vector2).lerp(to.normalized(), 1.0 - exp(-6.0 * dt)).normalized()
				sn["t"] = float(sn["t"]) + dt


func draw_snakes() -> void:
	for sn: Dictionary in snakes:
		var p: Vector2 = sn["p"]
		var d: Vector2 = sn["dir"]
		var st: float = sn["t"]
		var dead: bool = sn["dead"]
		for i in range(9, -1, -1):
			var wig := 0.0 if dead else sin(st * 11.0 - i * 0.8) * 2.0
			var sp := rproj(p - d * (i * 2.4) + d.orthogonal() * wig)
			var col := Color(0.2, 0.62, 0.22) if i % 2 == 0 else Color(0.12, 0.42, 0.16)
			if dead:
				col = col.darkened(0.45)
			draw_rect(Rect2(sp.x - 1, sp.y - 1, 3 if i < 8 else 2, 2), col)
			if i == 0:
				draw_rect(Rect2(sp.x - 1, sp.y - 2, 3, 3), col.lightened(0.15))
				draw_rect(Rect2(sp.x, sp.y - 2, 1, 1), Color(1.0, 0.9, 0.2) if not dead else c_dark)
				if not dead and fmod(st, 0.7) < 0.2:
					var tp := rproj(p + d * 3.0)
					draw_rect(Rect2(tp.x, tp.y - 1, 1, 1), Color(0.95, 0.2, 0.25))


func die(c: Vector2, size: float, rot: float, face: int, eye: float) -> void:
	draw_set_transform(c.round(), rot, Vector2.ONE)
	var h := roundf(size * 0.5)
	draw_rect(Rect2(-h - 1, -h - 1, h * 2 + 2, h * 2 + 2), c_dark)
	draw_rect(Rect2(-h, -h, h * 2, h * 2), Color(0.95, 0.92, 0.82))
	draw_rect(Rect2(-h, h - roundf(size * 0.12), h * 2, roundf(size * 0.12)), Color(0.74, 0.7, 0.62))
	draw_rect(Rect2(h - roundf(size * 0.1), -h, roundf(size * 0.1), h * 2), Color(0.82, 0.78, 0.7))
	var o := size * 0.27
	var spots := [[Vector2.ZERO], [Vector2(-o, -o), Vector2(o, o)], [Vector2(-o, -o), Vector2.ZERO, Vector2(o, o)], [Vector2(-o, -o), Vector2(o, -o), Vector2(-o, o), Vector2(o, o)], [Vector2(-o, -o), Vector2(o, -o), Vector2.ZERO, Vector2(-o, o), Vector2(o, o)], [Vector2(-o, -o), Vector2(o, -o), Vector2(-o, 0), Vector2(o, 0), Vector2(-o, o), Vector2(o, o)]]
	var pr := maxf(1.0, roundf(size * 0.09))
	for q: Vector2 in spots[clampi(face, 1, 6) - 1]:
		if face == 1:
			pr = maxf(2.0, roundf(size * 0.17))
		draw_rect(Rect2(roundf(q.x) - pr, roundf(q.y) - pr, pr * 2, pr * 2), Color(0.75, 0.05, 0.08) if face == 1 else c_dark)
		if face == 1 and eye > 0.0:
			# the single pip opens into a snake's eye
			oval(q, pr * 1.6, pr * 1.6 * eye, Color(1.0, 0.85, 0.15))
			draw_rect(Rect2(-1, -roundf(pr * 1.4 * eye), 2, roundf(pr * 1.4 * eye) * 2), c_dark)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func rays(c: Vector2, col: Color, t: float) -> void:
	for i in 24:
		if i % 2 == 0:
			var d := Vector2.from_angle(i * TAU / 24.0 + t * 0.3)
			draw_line(c + d * 60.0, c + d * 300.0, col, 5.0)


func strike_snake(from: Vector2, to: Vector2, pr: float, t: float, wr: float) -> void:
	var mid := (from + to) * 0.5 + Vector2(0, -50)
	var n := 34
	var last := Vector2.ZERO
	for i in n:
		var u := (i / float(n - 1)) * pr
		var q := from.lerp(mid, u).lerp(mid.lerp(to, u), u)
		q += Vector2(0, sin(t * 16.0 + i * 0.6) * wr * (1.0 - i / float(n)))
		draw_rect(Rect2(roundf(q.x) - 7, roundf(q.y) - 7, 14, 14), c_dark)
		last = q
	for i in n:
		var u2 := (i / float(n - 1)) * pr
		var q2 := from.lerp(mid, u2).lerp(mid.lerp(to, u2), u2)
		q2 += Vector2(0, sin(t * 16.0 + i * 0.6) * wr * (1.0 - i / float(n)))
		draw_rect(Rect2(roundf(q2.x) - 6, roundf(q2.y) - 6, 12, 12), Color(0.2, 0.62, 0.22) if i % 4 < 2 else Color(0.12, 0.42, 0.16))
		draw_rect(Rect2(roundf(q2.x) - 3, roundf(q2.y) + 2, 6, 4), Color(0.75, 0.8, 0.4))
	# the head: jaws wide, fangs first
	var sd := 1.0 if to.x > from.x else -1.0
	draw_rect(Rect2(last.x - 11, last.y - 12, 22, 12), c_dark)
	draw_rect(Rect2(last.x - 10, last.y - 11, 20, 10), Color(0.24, 0.7, 0.26))
	draw_rect(Rect2(last.x - 3 + sd * 2, last.y - 9, 4, 4), Color(1.0, 0.9, 0.2))
	draw_rect(Rect2(last.x - 2 + sd * 3, last.y - 9, 1, 4), c_dark)
	draw_rect(Rect2(last.x - 9, last.y - 1, 18, 5), Color(0.8, 0.1, 0.15))
	draw_rect(Rect2(last.x - 7, last.y - 1, 2, 6), c_white)
	draw_rect(Rect2(last.x + 5, last.y - 1, 2, 6), c_white)
	draw_rect(Rect2(last.x - 10, last.y + 4, 20, 5), Color(0.16, 0.5, 0.2))


# His sword on its own: hilt at h, blade pointing along ang.
func loose_sword(h: Vector2, ang: float, t: float) -> void:
	draw_set_transform(h.round(), ang, Vector2.ONE)
	draw_rect(Rect2(-12, -3, 12, 6), c_dark)
	draw_rect(Rect2(-11, -2, 10, 4), Color(0.25, 0.21, 0.3))
	draw_rect(Rect2(-1, -9, 5, 18), c_dark)
	draw_rect(Rect2(0, -8, 3, 16), Color(0.36, 0.3, 0.42))
	draw_rect(Rect2(4, -4, 48, 8), Color(0.55, 0.08, 0.04))
	draw_rect(Rect2(4, -3, 47, 6), Color(1.0, 0.59, 0.16))
	draw_rect(Rect2(4, -1, 46, 2), Color(1.0, 0.94, 0.5))
	for i in 8:
		var fl := absf(sin(t * 13.0 + i * 2.1))
		draw_rect(Rect2(8 + i * 5, -4 - roundf(fl * 6.0), 3, roundf(fl * 6.0)), Color(1.0, 0.45, 0.1))
		draw_rect(Rect2(10 + i * 5, 4, 2, roundf((1.0 - fl) * 4.0)), Color(0.9, 0.2, 0.05))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func chain(a: Vector2, b: Vector2, sag: float, t: float, shiver: float) -> void:
	var n := maxi(2, int(a.distance_to(b) / 6.0))
	for i in n + 1:
		var u := i / float(n)
		var q := a.lerp(b, u) + Vector2(0, sin(u * PI) * sag + sin(t * 60.0 + i * 1.3) * shiver * sin(u * PI))
		if i % 2 == 0:
			draw_rect(Rect2(roundf(q.x) - 3, roundf(q.y) - 2, 6, 4), c_dark)
			draw_rect(Rect2(roundf(q.x) - 2, roundf(q.y) - 1, 4, 2), Color(0.7, 0.72, 0.8))
		else:
			draw_rect(Rect2(roundf(q.x) - 2, roundf(q.y) - 3, 4, 6), c_dark)
			draw_rect(Rect2(roundf(q.x) - 1, roundf(q.y) - 2, 2, 4), Color(0.5, 0.52, 0.62))


func heart(c: Vector2, sc: float) -> void:
	var r := 6.0 * sc
	oval(c + Vector2(-r * 0.55, -r * 0.3), r * 0.85, r * 0.8, c_dark)
	oval(c + Vector2(r * 0.55, -r * 0.3), r * 0.85, r * 0.8, c_dark)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 1.4, 0), c + Vector2(r * 1.4, 0), c + Vector2(0, r * 1.7)]), c_dark)
	oval(c + Vector2(-r * 0.55, -r * 0.3), r * 0.7, r * 0.65, Color(0.85, 0.06, 0.1))
	oval(c + Vector2(r * 0.55, -r * 0.3), r * 0.7, r * 0.65, Color(0.7, 0.03, 0.08))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 1.15, 0), c + Vector2(r * 1.15, 0), c + Vector2(0, r * 1.4)]), Color(0.78, 0.04, 0.09))
	draw_rect(Rect2(roundf(c.x - r * 0.8), roundf(c.y - r * 0.6), 2, 2), Color(1.0, 0.6, 0.6))
	draw_rect(Rect2(roundf(c.x - 1), roundf(c.y - r * 1.3), 3, roundf(r * 0.6)), Color(0.55, 0.02, 0.06))


# The chain: the sword goes out, the kid comes back, and the heart comes out.
func draw_chain_scene(t: float, row: int) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.80, 0.86, 0.96))
	draw_rect(Rect2(0, 0, W, 70), Color(0.62, 0.72, 0.9))
	draw_rect(Rect2(0, 70, W, 3), Color(0.70, 0.79, 0.94))
	draw_rect(Rect2(0, 174, W, 2), Color(0.5, 0.6, 0.82))
	var dim := clampf(t / 0.6, 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), Color(0.14, 0.0, 0.05, 0.4 * dim))
	var mp := Vector2(80, 176)
	var pull := clampf((t - 2.3) / 0.5, 0.0, 1.0)
	var ex := lerpf(252.0, 152.0, pull * pull)
	var gy := 176.0
	var out := t >= 3.9
	# which Meph
	var mfr := 3
	var armed := true
	if t >= 0.7:
		armed = false
		mfr = 4
	if t >= 2.3 and t < 2.9:
		mfr = 3
	elif t >= 2.9 and t < 3.3:
		mfr = 0
	elif t >= 3.3 and t < 3.9:
		mfr = 4
	elif out:
		mfr = 7
	var hands := {0: Vector2(18, -30), 3: Vector2(-21, -78), 4: Vector2(51, -54), 7: Vector2(27, -90)}
	var lift := roundf(absf(sin(t * 9.0)) * 3.0) if out and t >= 4.6 else 0.0
	var mpos := mp + Vector2(0, -lift)
	var hand: Vector2 = mpos + hands[mfr]
	# the kid
	var chest := Vector2(ex - 9.0, gy - 42.0)
	if out:
		big(tex_kids, Rect2(9 * 32, row * 32, 32, 32), Vector2(ex + 8.0, gy), Vector2(16, 29), 3.0, -1)
		loose_sword(Vector2(ex - 34.0, gy - 18.0), 0.12, t)
	else:
		var kfr := 0 if t < 0.5 else 5
		var jx := roundf(sin(t * 50.0) * (1.5 if t >= 0.95 else 0.0))
		if pull > 0.0 and pull < 1.0:
			for i in 7:
				draw_rect(Rect2(ex + 30.0 + i * 12.0, gy - 60.0 + i * 8.0, 34, 1), Color(1, 1, 1, 0.6))
		big(tex_kids, Rect2(kfr * 32, row * 32, 32, 32), Vector2(ex + jx, gy), Vector2(16, 29), 3.0, -1)
	big(tex_meph, Rect2(mfr * 64, 0 if armed else 112, 64, 56), mpos, Vector2(26, 52), 3.0)
	if armed:
		sword_fire(mpos, mfr, 1.0, 3.0)
	elif not out:
		# sword in the air, then in the kid, the chain back to his fist either way
		var fly := clampf((t - 0.7) / 0.25, 0.0, 1.0)
		var h4: Vector2 = hands[4]
		var hilt: Vector2 = (mp + h4 + Vector2(10, 0)).lerp(chest + Vector2(-44, 0), fly)
		if t >= 0.95:
			hilt = chest + Vector2(-40.0 + roundf(sin(t * 50.0) * 1.5), 0)
		if t < 3.3:
			var slack := 14.0 * (1.0 - fly) + (0.0 if t < 2.9 else 10.0)
			chain(hand + Vector2(2, 2), hilt + Vector2(-10, 0), slack, t, 1.5 if t >= 0.95 and t < 2.9 else 0.0)
			loose_sword(hilt, 0.0, t)
			# the blade is in to the middle
			if t >= 0.95:
				draw_rect(Rect2(chest.x - 3, chest.y - 5, 8, 10), Color(0.7, 0.03, 0.08))
		else:
			loose_sword(chest + Vector2(-40, 14), 0.1, t)
			draw_rect(Rect2(chest.x - 8, chest.y - 8, 14, 14), Color(0.7, 0.03, 0.08))
	if out:
		var bt := fposmod(t - 4.0, 0.62)
		var beat := maxf(0.0, 1.0 - bt / 0.12) + (maxf(0.0, 1.0 - absf(bt - 0.2) / 0.1) * 0.7)
		heart(hand + Vector2(4, -10), 1.5 + 0.35 * minf(beat, 1.0))
		draw_rect(Rect2(152.0 - 20.0, gy - 44.0, 12, 12), Color(0.45, 0.02, 0.06))
		for i in 3:
			var ht := t - 4.6 - i * 0.22
			if ht >= 0.0:
				txto("HA", 196.0 + i * 28.0, 40.0 + i * 20.0 - roundf(absf(sin(ht * 10.0)) * 4.0), c_yellow, 2, 1, c_dark)
	# the three words
	var words := ["GET", "OVER", "HERE!"]
	var at := [1.2, 1.5, 1.9]
	var wx := 54.0
	if t < 3.2:
		for i in 3:
			var wt := t - float(at[i])
			if wt >= 0.0:
				var pop := roundf(maxf(0.0, 1.0 - wt / 0.1) * 6.0)
				txto(words[i], wx, 24 - pop, c_yellow if wt < 0.15 else c_white, 3, 0, c_dark)
			wx += String(words[i]).length() * 18.0 + 12.0


func fireball(c: Vector2, r: float, t: float, tail: float) -> void:
	for i in 12:
		# the tail it drags behind it
		var u := i / 11.0
		var tr := r * (1.0 - u * 0.75)
		var tp := c - Vector2(tail * u, sin(t * 30.0 + i * 0.9) * 3.0 * u)
		if tail > 0.0:
			oval(tp, tr, tr * 0.8, Color(0.9, 0.15 + 0.2 * (1.0 - u), 0.05, 0.85 - u * 0.6))
	var fl := 0.85 + 0.15 * sin(t * 47.0)
	oval(c, r * 1.25 * fl, r * 1.1 * fl, Color(0.9, 0.15, 0.05))
	oval(c, r * fl, r * 0.9 * fl, Color(1.0, 0.5, 0.1))
	oval(c + Vector2(1, 0), r * 0.66, r * 0.6, Color(1.0, 0.9, 0.4))
	oval(c + Vector2(2, 0), r * 0.33, r * 0.3, Color(1.0, 1.0, 0.9))
	for i in 8:
		var a := t * 9.0 + i * TAU / 8.0
		var d := r * (1.3 + 0.4 * sin(t * 21.0 + i))
		draw_rect(Rect2(roundf(c.x + cos(a) * d), roundf(c.y + sin(a) * d * 0.9), 2, 2), Color(1.0, 0.85, 0.3))


# The fireball: gi on, hands gathered at the hip, three syllables, and both palms out.
func draw_fireball_scene(t: float, row: int) -> void:
	draw_hell(1.0, t)
	draw_rect(Rect2(0, 180, W, 44), Color(0.2, 0.08, 0.1))
	draw_rect(Rect2(0, 180, W, 2), Color(0.42, 0.16, 0.14))
	for i in 9:
		draw_rect(Rect2(i * 40 - 10, 190 + (i % 2) * 9, 26, 1), Color(0.28, 0.11, 0.12))
	var mp := Vector2(72, 181)
	var kc := Vector2(250, 181)
	var pose := 0
	if t >= 1.0 and t < 2.0:
		pose = 1
	elif t >= 2.0 and t < 3.3:
		pose = 2
	var hit_t := 2.6
	var bob := roundf(absf(sin(t * 5.0)) * 2.0) if pose == 0 else 0.0
	var mpos := mp + Vector2(roundf(sin(t * 50.0)) if pose == 1 else 0.0, -bob)
	oval(mp + Vector2(4, 2), 34.0, 5.0, Color(0, 0, 0, 0.35))
	oval(kc + Vector2(0, 2), 20.0, 4.0, Color(0, 0, 0, 0.35))
	# the kid
	var burn := clampf((t - hit_t) / 1.3, 0.0, 1.0)
	if burn < 1.0:
		var g := 1.0 - burn
		var fr := 0 if t < 0.6 else 5
		if t >= hit_t:
			fr = 7 if int(t * 14.0) % 2 == 0 else 3
		var hgt := 1.0 - clampf((burn - 0.55) / 0.45, 0.0, 1.0)
		var kx := roundf(sin(t * 45.0) * (1.0 if t >= 0.6 else 0.0)) + (clampf((t - hit_t) / 0.2, 0.0, 1.0) * 8.0 if t >= hit_t else 0.0)
		draw_set_transform((kc + Vector2(kx, 0)).round(), 0.0, Vector2(-3.0, 3.0 * hgt))
		draw_texture_rect_region(tex_kids, Rect2(-16, -29, 32, 32), Rect2(fr * 32, row * 32, 32, 32), Color(g, g * g, g * g))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	big(tex_meph, Rect2(pose * 64, 224, 64, 56), mpos, Vector2(26, 52), 3.0)
	if pose == 1:
		# gathering it between his palms
		var ch := (t - 1.0) / 1.0
		var hc := mpos + Vector2(-12, -30)
		for i in 10:
			var ph := fposmod(t * 3.0 + i * 0.1, 1.0)
			var d := Vector2.from_angle(i * 2.4 + t) * (1.0 - ph) * 40.0
			draw_rect(Rect2(roundf(hc.x + d.x), roundf(hc.y + d.y * 0.8), 2, 2), Color(1.0, 0.8, 0.3, ph))
		fireball(hc, 3.0 + ch * 8.0, t, 0.0)
	elif pose == 2:
		var hand := mpos + Vector2(57, -48)
		var fu := clampf((t - 2.0) / (hit_t - 2.0), 0.0, 1.0)
		if t < hit_t:
			fireball(Vector2(lerpf(hand.x + 14.0, kc.x - 14.0, fu), hand.y + 4.0), 13.0, t, 46.0 * minf(1.0, fu * 3.0))
		var mf := 1.0 - (t - 2.0) / 0.2
		if mf > 0.0:
			oval(hand + Vector2(8, 3), 22.0 * mf + 6.0, 18.0 * mf + 5.0, Color(1.0, 0.9, 0.5, mf))
	if t >= hit_t:
		var die := 1.0 - clampf((t - 4.0) / 0.5, 0.0, 1.0)
		var up := clampf((t - hit_t) / 0.15, 0.0, 1.0)
		fire_column(kc + Vector2(4, 2), 62.0, 140.0 * up * die, t)
		flame_row(kc + Vector2(4, 4), 96.0 * die, 24.0 * die, t * 1.4, 2.0)
		var fl := 1.0 - (t - hit_t) / 0.16
		if fl > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.95, 0.7, fl))
		if t > 3.9:
			for i in 8:
				var su := clampf((t - 3.9) / 1.4 - i * 0.04, 0.0, 1.0)
				if su > 0.0:
					oval(kc + Vector2(sin(i * 2.4) * 20.0, -14.0 - su * 80.0 - i * 6.0), 8.0 + su * 10.0, 6.0 + su * 7.0, Color(0.25, 0.22, 0.26, 0.5 * (1.0 - su)))
	if t >= 4.5:
		# and the laugh
		for i in 3:
			var lt := t - 4.5 - i * 0.22
			if lt >= 0.0:
				var lpop := roundf(maxf(0.0, 1.0 - lt / 0.1) * 5.0) + roundf(absf(sin(t * 14.0 + i)) * 2.0)
				txto("HA", 122.0 + i * 32.0, 58.0 - i * 13.0 - lpop, c_red if i % 2 == 0 else c_yellow, 3, 0, c_dark)
	# the shout, a syllable at a time
	var words := ["HA", "-DOU", "-KEN!"]
	var at := [1.0, 1.45, 2.0]
	var wx := 30.0
	if t < 3.4:
		for i in 3:
			var wt := t - float(at[i])
			if wt >= 0.0:
				var pop := roundf(maxf(0.0, 1.0 - wt / 0.1) * 6.0)
				var big_w := i == 2
				txto(words[i], wx, (26 if not big_w else 22) - pop, c_yellow if wt < 0.15 else c_white, 3 if big_w else 2, 0, c_dark)
			wx += String(words[i]).length() * 12.0 + 2.0


# Snake eyes: the roll, the second die taking its time, and what the dice called up.
func draw_snake_eyes(t: float) -> void:
	var v := slay_victim
	draw_rect(Rect2(0, 0, W, H), Color(0.07, 0.01, 0.03))
	if t < 1.25:
		# 1. he shakes them and lets go
		rays(Vector2(120, 100), Color(0.3, 0.03, 0.08), t)
		var thrown := t >= 0.9
		var mfr := 4 if thrown else (7 if int(t * 12.0) % 2 == 0 else 0)
		var mp := Vector2(118.0 + (0.0 if thrown else roundf(sin(t * 40.0) * 2.0)), 186)
		big(tex_meph, Rect2(mfr * 64, 0, 64, 56), mp, Vector2(26, 52), 3.0)
		sword_fire(mp, mfr, 1.0, 3.0)
		if thrown:
			var u := (t - 0.9) / 0.35
			for i in 2:
				die(Vector2(190.0 + u * 150.0 + i * 22.0, 110.0 - sin(u * 2.4) * 40.0 + i * 16.0), 16.0, t * (17.0 + i * 5.0), 1 + int(t * 20.0 + i * 3) % 6, 0.0)
		else:
			txto("...", 196, 60, c_white, 2, 1, c_dark)
	elif t < 4.4:
		# 2. the table, coming closer
		var zm := 1.0 + clampf((t - 1.25) / 2.2, 0.0, 1.0)
		var cc := Vector2(160, 116)
		draw_rect(Rect2(0, 60, W, 150), Color(0.16, 0.05, 0.08))
		for i in 8:
			draw_rect(Rect2(0, 60 + i * 20, W, 1), Color(0.22, 0.08, 0.1))
		var sz := 20.0 * zm
		# the first die: a few bounces and it sits on a one
		var ua := clampf((t - 1.25) / 0.75, 0.0, 1.0)
		var pa := Vector2(lerpf(-30.0, 126.0, 1.0 - pow(1.0 - ua, 2.0)), 122.0 - absf(sin(ua * PI * 3.0)) * 34.0 * (1.0 - ua))
		var done_a := ua >= 1.0
		die(cc + (pa - cc) * zm, sz, 0.08 if done_a else t * 15.0, 1 if done_a else 1 + int(t * 18.0) % 6, clampf((t - 3.6) / 0.25, 0.0, 1.0))
		# the second: spins on a corner, teeters, and finally goes over
		var ub := clampf((t - 1.4) / 0.8, 0.0, 1.0)
		var pb := Vector2(lerpf(-30.0, 196.0, 1.0 - pow(1.0 - ub, 2.0)), 118.0 - absf(sin(ub * PI * 2.0)) * 30.0 * (1.0 - ub))
		var done_b := t >= 3.5
		var rot_b := -0.06
		var face_b := 1
		if not done_b:
			if t < 2.9:
				var slow := clampf((t - 2.2) / 0.7, 0.0, 1.0)
				rot_b = t * lerpf(15.0, 5.0, slow)
				face_b = 1 + int(t * lerpf(16.0, 5.0, slow)) % 6
			else:
				# balanced on its edge between a six and a one
				rot_b = PI / 4.0 + sin((t - 2.9) * 9.0) * 0.28 * (1.0 - (t - 2.9) / 0.6) - 0.5 * pow((t - 2.9) / 0.6, 4.0)
				face_b = 6 if t < 3.3 else 1
				pb.y -= 5.0
		die(cc + (pb - cc) * zm, sz, rot_b, face_b, clampf((t - 3.6) / 0.25, 0.0, 1.0))
		if t >= 3.5:
			var pop := roundf(maxf(0.0, 1.0 - (t - 3.5) / 0.12) * 10.0)
			var fl := 1.0 - (t - 3.5) / 0.15
			if fl > 0.0:
				draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, fl))
			txto("SNAKE EYES", 160, 30 - pop, c_red if int(t * 10.0) % 2 == 0 else c_yellow, 3, 1, c_dark)
	elif t < 7.3:
		# 3. the kid works out what that means
		var u3 := t - 4.4
		var c := Vector2(160, 100)
		rays(c, Color(0.35, 0.03, 0.08), t)
		var widen := clampf(u3 / 1.5, 0.0, 1.0)
		var bitten := t >= 6.2
		var jit := Vector2(roundf(sin(t * 60.0) * (0.5 + widen * 1.5)), roundf(cos(t * 47.0) * widen))
		big(tex_awe, Rect2(crow(v.cls) * 48, tm(v) * 48, 48, 48), c + jit, Vector2(24, 24), 3.0)
		for ex in 2:
			var ec := c + jit + Vector2(((17.5 if ex == 0 else 31.5) - 24.0) * 3.0, 9.0)
			if not bitten:
				# heavy lids that slide away as the eyes go wide, pupils shrinking to dots
				var lid := roundf((1.0 - widen) * 16.0)
				if lid > 0.0:
					draw_rect(Rect2(ec.x - 16, ec.y - 19, 34, lid), Color(0.16, 0.1, 0.14))
					draw_rect(Rect2(ec.x - 16, ec.y - 19 + lid, 34, 2), c_dark)
				var pr := roundf(lerpf(7.0, 3.0, widen))
				draw_rect(Rect2(ec.x - pr, ec.y - pr + roundf((1.0 - widen) * 4.0), pr * 2, pr * 2), c_dark)
			else:
				draw_rect(Rect2(ec.x - 12, ec.y - 12, 24, 24), Color(0.6, 0.02, 0.08))
				draw_rect(Rect2(ec.x - 9, ec.y - 4, 18, 30), Color(0.76, 0.05, 0.1))
		if t >= 6.0:
			var spr0 := clampf((t - 6.0) / 0.2, 0.0, 1.0)
			var wr := 5.0 if bitten else 0.0
			strike_snake(Vector2(-30, 10), c + Vector2(-19.5, 6), spr0, t, wr)
			strike_snake(Vector2(350, 10), c + Vector2(22.5, 6), spr0, t, wr)
		if bitten:
			var rf := 0.5 * (1.0 - clampf((t - 6.2) / 0.35, 0.0, 1.0))
			draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, rf))
	else:
		# 4. he thinks it is very funny
		rays(Vector2(160, 110), Color(0.5, 0.08, 0.05), t * 3.0)
		var ha := int(t * 9.0) % 2 == 0
		var mp2 := Vector2(150, 196.0 - (4.0 if ha else 0.0))
		big(tex_meph, Rect2((7 if ha else 0) * 64, 0, 64, 56), mp2, Vector2(26, 52), 3.0)
		sword_fire(mp2, 7 if ha else 0, 1.0, 3.0)
		for i in 3:
			var ht := t - 7.4 - i * 0.22
			if ht >= 0.0:
				txto("HA", 226.0 + i * 26.0, 44.0 + i * 22.0 - roundf(absf(sin(ht * 10.0)) * 4.0), c_yellow, 2, 1, c_dark)


# What comes back from the pit: a cloud of ash that drifts down and greys the snow.
func ash_puff(w: Vector2, amount: float = 1.0) -> void:
	var sp := proj(w)
	sfx("hit")
	for i in int(380 * amount):
		var q := Part.new()
		q.ash = true
		# a hard burst outward and upward, then a wider, slower billow behind it
		var burst := i % 3 != 0
		q.p = sp + Vector2(randf_range(-4, 4), randf_range(-2, 2))
		q.v = Vector2.from_angle(randf() * TAU) * (randf_range(20.0, 95.0) if burst else randf_range(4.0, 40.0)) * Vector2(1.0, 0.45)
		q.z = randf_range(3.0, 18.0)
		q.vz = randf_range(40.0, 150.0) if burst else randf_range(10.0, 70.0)
		q.life = 14.0
		q.s = 3 if randf() < 0.12 else (2 if randf() < 0.45 else 1)
		var g := randf_range(0.18, 0.62)
		q.col = Color(g, g, g * 1.06)
		parts.append(q)
	for i in int(26 * amount):
		# what was heaviest lands at once
		add_ash(sp + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 9.0) * Vector2(1.0, 0.5), randi_range(2, 4))


func add_ash(p: Vector2, size: int) -> void:
	if p.y >= HUD_Y - 1.0:
		return
	stains.append([p.round(), size, randf() < 0.4, randf_range(0.55, 0.9), 1])
	if stains.size() > 2200:
		stains.pop_front()


func stain_col(stn: Array) -> Color:
	if stn.size() > 4:
		return Color(0.2, 0.2, 0.23, float(stn[3])) if stn[2] else Color(0.36, 0.36, 0.4, float(stn[3]))
	var c := Color(0.52, 0.02, 0.08) if stn[2] else Color(0.76, 0.05, 0.1)
	if stn.size() > 3:
		c.a = float(stn[3])
	return c


func imp(x: float, y: float, col: Color, cheer: bool) -> void:
	# one of the crowd: horns, yellow eyes, arms in the air
	draw_rect(Rect2(x - 3, y - 7, 6, 7), col.darkened(0.25))
	draw_rect(Rect2(x - 3, y - 12, 6, 5), col)
	draw_rect(Rect2(x - 4, y - 14, 1, 3), Color(0.9, 0.85, 0.7))
	draw_rect(Rect2(x + 3, y - 14, 1, 3), Color(0.9, 0.85, 0.7))
	draw_rect(Rect2(x - 2, y - 10, 1, 1), Color(1.0, 0.9, 0.2))
	draw_rect(Rect2(x + 1, y - 10, 1, 1), Color(1.0, 0.9, 0.2))
	if cheer:
		draw_rect(Rect2(x - 5, y - 13, 1, 6), col)
		draw_rect(Rect2(x + 4, y - 13, 1, 6), col)
	else:
		draw_rect(Rect2(x - 5, y - 7, 1, 5), col)
		draw_rect(Rect2(x + 4, y - 7, 1, 5), col)


const PIT_G := Vector2(160, 176)


# The colosseum, in its own coordinates; z zooms about the grate in the floor.
func draw_pit(t: float, z: float, glow: float, wild: float) -> void:
	var off := Vector2(160, 176 if z <= 1.0 else 186) - PIT_G * z
	draw_set_transform(off, 0.0, Vector2(z, z))
	for i in 6:
		draw_rect(Rect2(-40, -60 + i * 16, 400, 16), Color(0.1 + i * 0.05, 0.0, 0.03))
	# sand
	draw_rect(Rect2(-40, 96, 400, 200), Color(0.36, 0.17, 0.13))
	for i in 46:
		draw_rect(Rect2(fposmod(i * 73.0, 330.0) - 5.0, 130.0 + fposmod(i * 37.0, 92.0), 3, 1), Color(0.27, 0.11, 0.1) if i % 2 == 0 else Color(0.46, 0.24, 0.17))
	# tiers of seats, bowed like the far side of a bowl, and the mob on them
	var cols := [Color(0.82, 0.12, 0.1), Color(0.6, 0.08, 0.14), Color(0.9, 0.36, 0.1), Color(0.5, 0.12, 0.4), Color(0.72, 0.1, 0.08)]
	for r in 5:
		var yb := 14.0 + r * 17.0
		var top := PackedVector2Array()
		var bot := PackedVector2Array()
		for i in 21:
			var x := -40.0 + i * 20.0
			var cv := 16.0 * pow((x - 160.0) / 170.0, 2.0)
			top.append(Vector2(x, yb + cv))
			bot.insert(0, Vector2(x, yb + cv + 40.0))
		top.append_array(bot)
		var wallrow := r == 4
		draw_colored_polygon(top, Color(0.33, 0.19, 0.2) if wallrow else (Color(0.2, 0.09, 0.13) if r % 2 == 0 else Color(0.15, 0.06, 0.1)))
		if wallrow:
			for i in 20:
				var x2 := -40.0 + i * 20.0
				var c0 := 16.0 * pow((x2 - 160.0) / 170.0, 2.0)
				var c1 := 16.0 * pow((x2 - 140.0) / 170.0, 2.0)
				draw_line(Vector2(x2, yb + c0 + 1.0), Vector2(x2 + 20.0, yb + c1 + 1.0), Color(0.5, 0.32, 0.3), 2.0)
				if i % 2 == 0:
					draw_rect(Rect2(x2 + 6, yb + c0 + 8, 2, 14), Color(0.22, 0.11, 0.13))
			for i in 5:
				var tx := 24.0 + i * 68.0
				var ty := yb + 16.0 * pow((tx - 160.0) / 170.0, 2.0) + 12.0
				draw_rect(Rect2(tx, ty, 2, 8), Color(0.12, 0.06, 0.06))
				var fh := 4.0 + roundf(absf(sin(t * 11.0 + i * 2.0)) * 4.0)
				draw_rect(Rect2(tx - 1, ty - fh, 4, fh), Color(1.0, 0.45, 0.1))
				draw_rect(Rect2(tx, ty - fh + 2, 2, fh - 2), Color(1.0, 0.9, 0.4))
		else:
			for i in 27:
				var ix := -30.0 + i * 14.5 + (r % 2) * 7.0
				var h := fposmod(sin(i * 12.9898 + r * 78.233) * 43758.5453, 1.0)
				var hop := absf(sin(t * (6.0 + h * 5.0 + wild * 7.0) + h * 20.0))
				var iy := yb + 16.0 * pow((ix - 160.0) / 170.0, 2.0) + 16.0 - roundf(hop * (2.0 + wild * 3.0))
				imp(roundf(ix), iy, cols[int(h * 97.0) % 5], hop > 0.45)
	# the grate
	oval(PIT_G, 34.0, 13.0, Color(0.5, 0.32, 0.3))
	oval(PIT_G, 31.0, 11.0, Color(0.05, 0.02, 0.03))
	if glow > 0.0:
		var fl := 0.8 + 0.2 * sin(t * 23.0)
		oval(PIT_G, 31.0, 11.0, Color(1.0, 0.35, 0.05, clampf(glow * fl, 0.0, 1.0)))
		oval(PIT_G + Vector2(0, 1), 20.0, 7.0, Color(1.0, 0.85, 0.3, clampf((glow - 0.4) * 1.5 * fl, 0.0, 1.0)))
	for i in range(-3, 4):
		var bx := i * 8.0
		var bh := roundf(11.0 * sqrt(1.0 - pow(bx / 31.0, 2.0)))
		draw_rect(Rect2(PIT_G.x + bx - 1, PIT_G.y - bh, 2, bh * 2), Color(0.2, 0.17, 0.2))
	for i in range(-1, 2):
		var by := i * 6.0
		var bw := roundf(31.0 * sqrt(1.0 - pow(by / 11.0, 2.0)))
		draw_rect(Rect2(PIT_G.x - bw, PIT_G.y + by - 1, bw * 2, 1), Color(0.2, 0.17, 0.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# A roaring pillar of flame standing on c.
func fire_column(c: Vector2, w: float, h: float, t: float) -> void:
	if h < 2.0:
		return
	var n := maxi(3, int(w / 5.0))
	for i in n:
		var u := (i + 0.5) / n
		var x := roundf(c.x - w * 0.5 + u * w - 3.0)
		var k := 0.72 + 0.28 * absf(sin(t * 13.0 + i * 1.9)) * absf(sin(t * 7.1 + i * 0.7))
		var hh := roundf(h * k * (0.55 + 0.45 * sin(PI * u)))
		draw_rect(Rect2(x, c.y - hh, 7, hh), Color(0.85, 0.1, 0.05))
		draw_rect(Rect2(x + 1, c.y - roundf(hh * 0.82), 5, roundf(hh * 0.82)), Color(1.0, 0.5, 0.1))
		if u > 0.2 and u < 0.8:
			draw_rect(Rect2(x + 2, c.y - roundf(hh * 0.62), 4, roundf(hh * 0.62)), Color(1.0, 0.9, 0.4))
		if u > 0.38 and u < 0.62:
			draw_rect(Rect2(x, c.y - roundf(hh * 0.4), 7, roundf(hh * 0.4)), Color(1.0, 1.0, 0.85))
	for i in 22:
		var ph := fposmod(t * (0.9 + (i % 5) * 0.23) + i * 0.137, 1.0)
		draw_rect(Rect2(roundf(c.x + sin(i * 4.1 + t * 3.0) * w * 0.7), roundf(c.y - ph * h * 1.15), 2, 2), Color(1.0, 0.8, 0.3, 1.0 - ph))


func tinted(tex: Texture2D, src: Rect2, at: Vector2, anchor: Vector2, sc: float, face: int, mod: Color) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(sc * face, sc))
	draw_texture_rect_region(tex, Rect2(-anchor, src.size), src, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Sent down to the pit: the puff, the colosseum, the look around, the look down, the inferno.
func draw_pitfall(t: float, row: int) -> void:
	var v := slay_victim
	var kid := Rect2(5 * 32, row * 32, 32, 32)
	if t < 1.0:
		# 1. up top: one gesture and a puff of flame where the kid stood
		draw_rect(Rect2(0, 0, W, H), Color(0.80, 0.86, 0.96))
		draw_rect(Rect2(0, 0, W, 70), Color(0.62, 0.72, 0.9))
		draw_rect(Rect2(0, 172, W, 2), Color(0.5, 0.6, 0.82))
		var mfr := 0 if t < 0.2 else 7
		big(tex_meph, Rect2(mfr * 64, 0, 64, 56), Vector2(92, 176), Vector2(26, 52), 3.0)
		sword_fire(Vector2(92, 176), mfr, 1.0, 3.0)
		var kc := Vector2(226, 176)
		if t < 0.5:
			big(tex_kids, kid, kc + Vector2(roundf(sin(t * 50.0) * 1.5), 0), Vector2(16, 29), 3.0, -1)
		if t >= 0.35:
			var pu := (t - 0.35) / 0.65
			var ph := sin(clampf(pu / 0.55, 0.0, 1.0) * PI) * 120.0
			fire_column(kc, 60.0, ph, t)
			for i in 9:
				# and the smoke it leaves
				var su := clampf(pu * 1.4 - i * 0.05, 0.0, 1.0)
				if su > 0.25:
					oval(kc + Vector2(sin(i * 2.4) * 22.0, -18.0 - su * 70.0 - i * 5.0), 9.0 + su * 9.0, 7.0 + su * 6.0, Color(0.3, 0.26, 0.3, 0.55 * (1.0 - su)))
			var fl := 1.0 - (t - 0.35) / 0.15
			if fl > 0.0:
				draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.7, 0.3, fl))
	elif t < 3.1:
		# 2. the colosseum, and a very small kid in the middle of it
		var u := t - 1.0
		draw_pit(t, 1.0, 0.0, 0.3)
		var drop := clampf(u / 0.3, 0.0, 1.0)
		oval(PIT_G + Vector2(0, 2), 9.0, 3.0, Color(0, 0, 0, 0.4))
		if u < 0.55:
			fire_column(PIT_G + Vector2(0, 2), 22.0, sin(clampf(u / 0.55, 0.0, 1.0) * PI) * 44.0, t)
		if drop >= 0.6:
			var face := 1 if int(u / 0.45) % 2 == 0 else -1
			big(tex_kids, kid, PIT_G + Vector2(0, 2), Vector2(16, 29), 1.0, face)
		# a shaft of light on them
		draw_colored_polygon(PackedVector2Array([Vector2(146, 0), Vector2(174, 0), Vector2(186, 180), Vector2(134, 180)]), Color(1.0, 0.8, 0.5, 0.1))
		for i in 6:
			draw_rect(Rect2(0, i * 6, W, 6), Color(0, 0, 0, 0.5 * (6 - i) / 6.0))
		var fin := 1.0 - u / 0.25
		if fin > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.6, 0.2, fin))
	elif t < 5.4:
		# 3. the face: left, right ... and down
		var u2 := t - 3.1
		draw_rect(Rect2(0, 0, W, H), Color(0.12, 0.01, 0.04))
		var cols := [Color(0.5, 0.07, 0.08), Color(0.38, 0.05, 0.1), Color(0.55, 0.2, 0.07)]
		draw_set_transform(Vector2(-20, 20), 0.0, Vector2(3, 3))
		for r in 2:
			draw_rect(Rect2(0, 20 + r * 22, 130, 30), Color(0.14, 0.05, 0.08) if r == 0 else Color(0.1, 0.03, 0.06))
			for i in 9:
				var hop := absf(sin(t * (7.0 + i % 3) + i * 1.7 + r))
				imp(8.0 + i * 14.0 + r * 7.0, 34.0 + r * 22.0 - roundf(hop * 2.0), cols[(i + r) % 3], hop > 0.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_rect(Rect2(0, 0, W, H), Color(0.1, 0.0, 0.03, 0.45))
		var look := Vector2.ZERO
		if u2 < 0.4:
			look = Vector2.ZERO
		elif u2 < 0.85:
			look = Vector2(-3, 0)
		elif u2 < 1.3:
			look = Vector2(3, 0)
		elif u2 < 1.6:
			look = Vector2(-3, -1)
		elif u2 < 1.9:
			look = Vector2.ZERO
		else:
			look = Vector2(0, 3)
		var down := clampf((u2 - 1.9) / 0.4, 0.0, 1.0)
		var c := Vector2(160, 100) + Vector2(roundf(look.x * 1.5), roundf(look.y * 1.5))
		if u2 >= 1.9:
			c.x += roundf(sin(t * 55.0) * 1.5)
		var heat := clampf((u2 - 1.9) / 0.4, 0.0, 1.0)
		big(tex_awe, Rect2(crow(v.cls) * 48, tm(v) * 48, 48, 48), c, Vector2(24, 24), 3.0)
		for ex in 2:
			var ecx := (17.5 if ex == 0 else 31.5) - 24.0 + look.x
			var ecy := 27.0 - 24.0 + look.y
			var pr := 4 if u2 < 1.9 else 3
			draw_rect(Rect2(c.x + roundf((ecx - pr * 0.5) * 3.0), c.y + roundf((ecy - pr * 0.5) * 3.0), pr * 3, pr * 3), c_dark)
			draw_rect(Rect2(c.x + roundf((ecx - pr * 0.5) * 3.0) + 3, c.y + roundf((ecy - pr * 0.5) * 3.0) + 3, 3, 3), Color(1.0, 0.6 + 0.4 * (1.0 - heat), 1.0 - heat))
		if heat > 0.0:
			# the light coming up from under them
			for i in 9:
				draw_rect(Rect2(0, H - 14 - (i + 1) * 12, W, 12), Color(1.0, 0.45, 0.08, heat * 0.5 * (9 - i) / 9.0 * (0.8 + 0.2 * sin(t * 21.0))))
			for i in 16:
				var ph2 := fposmod(t * (0.7 + (i % 4) * 0.2) + i * 0.21, 1.0)
				draw_rect(Rect2(roundf(fposmod(i * 61.0, 320.0)), roundf(210.0 - ph2 * 130.0 * heat), 2, 2), Color(1.0, 0.8, 0.3, (1.0 - ph2) * heat))
	else:
		# 4. the grate under their boots, and what comes up through it
		var u3 := t - 5.4
		var erupt := clampf((u3 - 0.4) / 0.25, 0.0, 1.0)
		var wild := 1.0 if erupt > 0.0 else 0.4
		draw_pit(t, 2.0, clampf(0.35 + u3 * 1.6, 0.0, 1.0), wild)
		var base := Vector2(160, 190)
		var burn := clampf((u3 - 0.4) / 0.8, 0.0, 1.0)
		if burn < 1.0:
			var g := 1.0 - burn
			var fr := 5 if erupt <= 0.0 else (7 if int(t * 14.0) % 2 == 0 else 3)
			var hgt := 1.0 - clampf((burn - 0.55) / 0.45, 0.0, 1.0)
			draw_set_transform((base + Vector2(roundf(sin(t * 48.0) * (1.0 + erupt * 2.0)), 0)).round(), 0.0, Vector2(2.0, 2.0 * hgt))
			draw_texture_rect_region(tex_kids, Rect2(-16, -29, 32, 32), Rect2(fr * 32, row * 32, 32, 32), Color(g, g * g, g * g))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if erupt > 0.0:
			var die := 1.0 - clampf((u3 - 1.5) / 0.4, 0.0, 1.0)
			fire_column(base + Vector2(0, 8), 30.0 + 44.0 * erupt, 230.0 * erupt * die, t)
			flame_row(base + Vector2(0, 14), 120.0 * die, 30.0 * die, t * 1.4, 1.0)
			draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.4, 0.05, 0.22 * die))
			var fl2 := 1.0 - (u3 - 0.4) / 0.18
			if fl2 > 0.0:
				draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.95, 0.7, fl2))
		else:
			for i in 10:
				var ph3 := fposmod(t * 1.3 + i * 0.31, 1.0)
				draw_rect(Rect2(roundf(base.x + sin(i * 3.7) * 44.0), roundf(base.y + 6.0 - ph3 * 46.0), 2, 2), Color(1.0, 0.8, 0.3, 1.0 - ph3))


func big(tex: Texture2D, src: Rect2, at: Vector2, anchor: Vector2, sc: float, face: int = 1, rot: float = 0.0) -> void:
	draw_set_transform(at.round(), rot, Vector2(sc * face, sc))
	draw_texture_rect_region(tex, Rect2(-anchor, src.size), src)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_rift(c: Vector2, open: float, halfw: float) -> void:
	if open <= 0.01:
		return
	for i in 4:
		oval(c, (halfw * 0.9 + i * 22.0) * open, (10.0 + i * 7.0) * open, Color(1.0, 0.3, 0.05, 0.10))
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	var lip := PackedVector2Array()
	var lipb := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		var x := lerpf(-halfw, halfw, u) * maxf(open, 0.35)
		var half := (11.0 * sin(PI * u) + 1.0) * open
		var jag := (3.0 if i % 2 == 0 else -2.0) * open * sin(PI * u)
		top.append(c + Vector2(x, -half + jag))
		bot.append(c + Vector2(x, half * 0.8 + jag))
		lip.append(c + Vector2(x * 1.08, -half * 1.5 + jag - 1.0))
		lipb.append(c + Vector2(x * 1.08, half * 1.3 + jag + 1.0))
	bot.reverse()
	lipb.reverse()
	draw_colored_polygon(lip + lipb, Color(1.0, 0.55, 0.1))
	draw_colored_polygon(top + bot, Color(0.16, 0.0, 0.03))


func draw_slay() -> void:
	var t := slay_t
	var v := slay_victim
	var row := crow(v.cls) * 2 + tm(v)
	if slay_kind == 3:
		draw_snowcut(t, row)
	elif slay_kind == 4:
		draw_pitfall(t, row)
	elif slay_kind == 5:
		draw_snake_eyes(t)
	elif slay_kind == 6:
		draw_fireball_scene(t, row)
	elif slay_kind == 7:
		draw_chain_scene(t, row)
	elif slay_kind == 2:
		draw_rip(t, row)
	elif slay_kind == 0:
		draw_rect(Rect2(0, 0, W, H), Color(0.07, 0.01, 0.03))
		if t < 1.25:
			# 1. the face
			var c := Vector2(160, 96)
			for i in 24:
				if i % 2 == 0:
					var d := Vector2.from_angle(i * TAU / 24.0 + sin(t * 3.0) * 0.06)
					draw_line(c + d * 78.0, c + d * 280.0, Color(0.45, 0.04, 0.1), 4.0)
			var jit := Vector2(roundf(sin(t * 60.0) * 1.5), roundf(cos(t * 47.0)))
			big(tex_terror, Rect2(crow(v.cls) * 48, tm(v) * 48, 48, 48), c + jit, Vector2(24, 24), 3.0)
			var words := ["OH", "MY", "GOD..."]
			var wx := [88.0, 124.0, 160.0]
			for wi in 3:
				var wt := t - (0.15 + wi * 0.3)
				if wt >= 0.0:
					# each word drops in with a little bounce
					var pop := roundf(maxf(0.0, 1.0 - wt / 0.1) * 6.0)
					txto(words[wi], wx[wi], 178 - pop, c_yellow if wt < 0.12 else c_white, 2, 0, c_dark)
		else:
			# 2. the long slow wind-up, 3. the cut, 4. the mess
			var struck := t >= 2.9
			var burst := t >= 3.25
			draw_rect(Rect2(0, 172, W, 52), Color(0.78, 0.84, 0.95))
			draw_rect(Rect2(0, 172, W, 2), Color(0.5, 0.6, 0.82))
			var spd := 1100.0 if struck else 26.0
			for i in 11:
				var ly := 18.0 + i * 14.0
				var lx := fposmod(i * 97.0 - t * spd, 420.0) - 60.0
				draw_rect(Rect2(lx, ly, 70 if struck else 40, 1), Color(0.55, 0.1, 0.16, 0.7))
			var u := clampf((t - 1.25) / 1.65, 0.0, 1.0)
			var mx := 268.0 if struck else 96.0 - 14.0 * u * u
			var mfr := 4 if struck else (0 if t < 1.75 else 3)
			var ex := 222.0
			if not struck:
				flame_row(Vector2(mx - 6.0, 173), 70.0, 26.0 * u, t * 0.35, 0.0)
				ex += roundf(sin(t * 55.0) * (1.0 + u))
			big(tex_meph, Rect2(mfr * 64, 0, 64, 56), Vector2(mx, 174), Vector2(26, 52), 3.0)
			sword_fire(Vector2(mx, 174), mfr, 1.0, 3.0)
			big(tex_kids, Rect2((9 if burst else 5) * 32, row * 32, 32, 32), Vector2(ex, 174), Vector2(16, 29), 3.0, -1)
			if not struck:
				# heartbeat vignette for the slow part
				var beat := 0.25 + 0.2 * absf(sin(t * 5.0))
				for i in 5:
					draw_rect(Rect2(0, i * 5, W, 5), Color(0, 0, 0, beat * (5 - i) / 5.0))
					draw_rect(Rect2(0, H - (i + 1) * 5, W, 5), Color(0, 0, 0, beat * (5 - i) / 5.0))
			else:
				var la := 1.0 - clampf((t - 3.25) / 0.5, 0.0, 1.0)
				draw_line(Vector2(120, 158), Vector2(316, 70), Color(1.0, 0.95, 0.6, la), 3.0)
				draw_line(Vector2(120, 156), Vector2(316, 68), Color(1, 1, 1, la), 1.0)
				var fl := 1.0 - (t - 2.9) / 0.14
				if fl > 0.0:
					draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, fl))
				if burst:
					var rf := 0.5 * (1.0 - clampf((t - 3.25) / 0.3, 0.0, 1.0))
					draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, rf))
	else:
		# the ground opens, hands come up, and down they go
		draw_rect(Rect2(0, 0, W, H), Color(0.80, 0.86, 0.96))
		draw_rect(Rect2(0, 0, W, 70), Color(0.62, 0.72, 0.9))
		draw_rect(Rect2(0, 70, W, 3), Color(0.70, 0.79, 0.94))
		var dim := clampf(t / 0.8, 0.0, 1.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.14, 0.0, 0.05, 0.45 * dim))
		var c := Vector2(160, 158)
		var open := clampf((t - 0.2) / 0.8, 0.0, 1.0)
		if t > 2.75:
			open = 1.0 - clampf((t - 2.75) / 0.1, 0.0, 1.0)
		draw_rift(c, open, 84.0)
		var sink := pow(clampf((t - 1.5) / 1.2, 0.0, 1.0), 1.4)
		var gone := t >= 2.8
		var hx := [-50.0, 52.0, -30.0, 32.0]
		var hlean := [0.4, -0.4, 0.5, -0.5]
		for pass_i in 2:
			for i in range(pass_i * 2, pass_i * 2 + 2):
				var rin := clampf((t - 0.85 - i * 0.12) / 0.35, 0.0, 1.0)
				var rout := 1.0 - clampf((sink - 0.3) / 0.7, 0.0, 1.0) * 0.85
				var reach0 := 0.0 if t > 2.75 else rin * rout
				var hh := roundf((40.0 if i < 2 else 24.0) * reach0)
				if hh > 1.0:
					draw_set_transform(c + Vector2(hx[i], 3), hlean[i] + sin(t * 9.0 + i) * 0.14, Vector2(3, 3))
					draw_texture_rect_region(tex_hand, Rect2(-10, -hh, 20, hh), Rect2(0, 0, 20, hh))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if pass_i == 0 and not gone:
				# the victim, clawing upward and being hauled back down
				var struggle := (1.0 - sink) * absf(sin(t * 13.0)) * 4.0 if t > 1.2 else 0.0
				var dpx := clampf(sink * 31.0 - struggle, 0.0, 30.0)
				var vh := roundf(30.0 - dpx)
				var fr := 5 if t < 1.0 else (7 if int(t * 11.0) % 2 == 0 else 3)
				if vh > 0.0:
					draw_set_transform(c + Vector2(roundf(sin(t * 40.0) * (1.5 if t > 1.0 else 0.0)), 3), 0.0, Vector2(3, 3))
					draw_texture_rect_region(tex_kids, Rect2(-16, -vh, 32, vh), Rect2(fr * 32, row * 32, 32, vh))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if open > 0.0:
			flame_row(c + Vector2(0, 10), 170.0 * open, 18.0 * open, t * 1.3, 2.0)
		if t > 2.85:
			for i in 12:
				draw_rect(Rect2(c.x - 66 + i * 11, c.y - 1 + (2 if i % 2 == 0 else 0), 11, 2), Color(0.3, 0.02, 0.05))
			var rf2 := 0.45 * (1.0 - clampf((t - 2.95) / 0.3, 0.0, 1.0))
			if t >= 2.95:
				draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.0, 0.05, rf2))
	for stn: Array in cstains:
		var sp0: Vector2 = stn[0]
		var ss0: int = stn[1]
		draw_rect(Rect2(sp0.x, sp0.y, ss0, ss0), Color(0.52, 0.02, 0.08) if stn[2] else Color(0.76, 0.05, 0.1))
		if ss0 > 4:
			draw_rect(Rect2(sp0.x + 1, sp0.y + ss0, 2, ss0 + 2), Color(0.76, 0.05, 0.1))
	for q in cparts:
		draw_rect(Rect2(roundf(q.p.x), roundf(q.p.y), q.s, q.s), q.col)
	draw_rect(Rect2(0, 0, W, 14), Color.BLACK)
	draw_rect(Rect2(0, H - 14, W, 14), Color.BLACK)
	var out := clampf((t - slay_len() + 0.25) / 0.25, 0.0, 1.0)
	if out > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0.3, 0.0, 0.03, out))


var img_kids: Image = null


# first and last solid pixel of one row of a 32-wide sprite cell
func row_extent(sx: int, sy: int) -> Vector2:
	if img_kids == null:
		img_kids = tex_kids.get_image()
	# the solid run through the middle only: twig arms either side do not count
	var a := 16.0
	var b := 16.0
	while a > 0.0 and img_kids.get_pixel(sx + int(a) - 1, sy).a > 0.5:
		a -= 1.0
	while b < 31.0 and img_kids.get_pixel(sx + int(b) + 1, sy).a > 0.5:
		b += 1.0
	return Vector2(a, b)


# The last snowman: one flat cut, the top half rolls away and the rest fountains.
func draw_snowcut(t: float, row: int) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.07, 0.01, 0.03))
	var struck := t >= 0.9
	var spd := 900.0 if struck and t < 1.3 else 20.0
	for i in 11:
		var lx := fposmod(i * 97.0 - t * spd, 420.0) - 60.0
		draw_rect(Rect2(lx, 18.0 + i * 14.0, 70 if struck and t < 1.3 else 40, 1), Color(0.55, 0.1, 0.16, 0.7))
	draw_rect(Rect2(0, 172, W, 52), Color(0.78, 0.84, 0.95))
	draw_rect(Rect2(0, 172, W, 2), Color(0.5, 0.6, 0.82))
	var base := Vector2(206, 174)
	var cutv := 17.0  # the cut, in sprite rows from the top
	var src := Rect2(8 * 32, row * 32, 32, 32)
	var split := t >= 1.3
	# bottom half
	draw_set_transform(base, 0.0, Vector2(3, 3))
	draw_texture_rect_region(tex_kids, Rect2(-16, -29 + cutv, 32, 32 - cutv), Rect2(src.position.x, src.position.y + cutv, 32, 32 - cutv))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if split:
		# the cut face is exactly as wide as the snowman is at that row
		var ext := row_extent(int(src.position.x), int(src.position.y + cutv) + 1)
		var cx0 := base.x + (ext.x - 16.0) * 3.0
		var cw := (ext.y - ext.x + 1.0) * 3.0
		draw_rect(Rect2(cx0, base.y - 36, cw, 3), Color(0.7, 0.04, 0.08))
		draw_rect(Rect2(cx0 + 3, base.y - 36, cw - 6, 1), Color(0.95, 0.15, 0.15))
	# top half: slides, drops, rolls away
	var u := clampf((t - 1.3) / 1.5, 0.0, 1.0)
	var c0 := base + Vector2(0, (-29.0 + cutv * 0.5) * 3.0)
	var drop := clampf(u * 2.4, 0.0, 1.0)
	var tc := c0 + Vector2(8.0 * minf(1.0, u * 6.0) + u * 100.0, drop * drop * 38.0 - absf(sin(u * 14.0)) * 5.0 * (1.0 - u))
	draw_set_transform(tc.round(), u * TAU * 1.5, Vector2(3, 3))
	draw_texture_rect_region(tex_kids, Rect2(-16, -cutv * 0.5, 32, cutv), Rect2(src.position.x, src.position.y, 32, cutv))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# him
	var w := clampf(t / 0.9, 0.0, 1.0)
	var mx := 268.0 if struck else 92.0 - 12.0 * w * w
	var mfr := 4 if struck and t < 1.6 else (3 if not struck else (7 if t >= 2.9 and int(t * 6.0) % 2 == 0 else 0))
	var mface := -1.0 if struck and t >= 1.6 else 1.0
	big(tex_meph, Rect2(mfr * 64, 0, 64, 56), Vector2(mx, 174), Vector2(26, 52), 3.0, int(mface))
	sword_fire(Vector2(mx, 174), mfr, mface, 3.0)
	if struck:
		var la := 1.0 - clampf((t - 0.9) / 0.5, 0.0, 1.0)
		draw_line(Vector2(110, base.y - 36), Vector2(316, base.y - 36), Color(1.0, 0.95, 0.6, la), 3.0)
		draw_line(Vector2(110, base.y - 37), Vector2(316, base.y - 37), Color(1, 1, 1, la), 1.0)
		var fl := 1.0 - (t - 0.9) / 0.14
		if fl > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, fl))
	if t >= 2.9:
		txto("HA HA HA!", 160 + roundf(sin(t * 40.0) * 2.0), 20, c_red if int(t * 10.0) % 2 == 0 else c_yellow, 2, 1, c_dark)


# Lifted overhead, torn in two, and the halves burn away to ash in his hands.
func draw_rip(t: float, row: int) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.07, 0.01, 0.03))
	for i in 16:
		if i % 2 == 0:
			var d := Vector2.from_angle(i * TAU / 16.0 + t * 0.3)
			draw_line(Vector2(160, 100) + d * 90.0, Vector2(160, 100) + d * 300.0, Color(0.4, 0.03, 0.08), 5.0)
	draw_rect(Rect2(0, 172, W, 52), Color(0.78, 0.84, 0.95))
	draw_rect(Rect2(0, 172, W, 2), Color(0.5, 0.6, 0.82))
	var ripped := t >= 1.9
	var laugh := t >= 2.35 and t < 4.9
	var soak := clampf((t - 1.9) / 1.2, 0.0, 1.0)
	var bob := roundf(absf(sin(t * 17.0)) * 3.0) if laugh else 0.0
	var mp := Vector2(160, 174 - bob)
	draw_set_transform(mp, 0.0, Vector2(2, 2))
	# his sword waits in the snow beside him
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var sx := 216.0
	draw_rect(Rect2(sx - 3, 112, 7, 11), c_dark)
	draw_rect(Rect2(sx - 2, 113, 5, 9), Color(0.25, 0.21, 0.3))
	draw_rect(Rect2(sx - 1, 114, 1, 7), Color(0.42, 0.36, 0.5))
	draw_rect(Rect2(sx - 9, 122, 19, 5), c_dark)
	draw_rect(Rect2(sx - 8, 123, 17, 3), Color(0.36, 0.3, 0.42))
	draw_rect(Rect2(sx - 4, 127, 9, 46), Color(0.55, 0.08, 0.04))
	draw_rect(Rect2(sx - 3, 127, 7, 46), Color(1.0, 0.59, 0.16))
	draw_rect(Rect2(sx - 1, 127, 2, 46), Color(1.0, 0.94, 0.5))
	var ft := Time.get_ticks_msec() / 1000.0
	for i in 9:
		var fy := 131.0 + i * 5.0
		for sd in 2:
			var dirx := -1.0 if sd == 0 else 1.0
			var fl2 := absf(sin(ft * 12.0 + i * 2.1 + sd * 1.3)) * 0.6 + absf(sin(ft * 7.3 + i * 0.9 + sd)) * 0.4
			var fw := roundf(2.0 + 6.0 * fl2)
			var lift := roundf(fl2 * 5.0)
			draw_rect(Rect2(sx + (4.0 if sd == 1 else -3.0 - fw), fy - lift, fw, 3), Color(0.95, 0.25, 0.05, 0.9))
			draw_rect(Rect2(sx + (4.0 if sd == 1 else -3.0 - fw * 0.6), fy - lift - 2.0, roundf(fw * 0.6), 2), Color(1.0, 0.65, 0.15))
			if i % 3 == sd:
				var ph := fmod(ft * 1.3 + i * 0.31, 1.0)
				draw_rect(Rect2(sx + dirx * (6.0 + ph * 6.0), fy - 6.0 - ph * 16.0, 2, 2), Color(1.0, 0.85, 0.35, 1.0 - ph))
	oval(Vector2(sx, 174), 12.0, 3.5, Color(0.93, 0.96, 1.0))
	oval(Vector2(sx - 1, 173), 7.0, 2.5, Color(1, 1, 1))
	draw_set_transform(mp, 0.0, Vector2(2, 2))
	draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(0, 168, 64, 56), Color(1.0, 1.0 - 0.5 * soak, 1.0 - 0.5 * soak))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var up_a := clampf((t - 0.5) / 0.4, 0.0, 1.0)
	var strain := clampf((t - 0.9) / 1.0, 0.0, 1.0)
	var sep := strain * 4.0 + sin(t * 50.0) * strain
	if ripped:
		sep = 5.0 + 15.0 * clampf((t - 1.9) / 0.12, 0.0, 1.0)
	var cy := 85.0 - bob  # just above his horns
	var hl := Vector2(160.0 - 16.0 - sep, cy)
	var hr := Vector2(160.0 + 16.0 + sep, cy)
	var burn := clampf((t - 3.6) / 1.0, 0.0, 1.0)
	# arms: out of the sides of his body, bent at the elbow, up to what he is holding
	for si in 2:
		var sd := -1.0 if si == 0 else 1.0
		var sh := mp + Vector2(sd * 13.0 + 1.0, -38.0)
		var rest := sh + Vector2(sd * 9.0, 24.0)
		var held: Vector2 = (hl if si == 0 else hr) + Vector2(0, 12)
		var hand := rest.lerp(held, up_a)
		var elbow := sh.lerp(hand, 0.5) + Vector2(sd * 6.0 * up_a, 3.0 * up_a)
		for pass_i in 2:
			var wd := 9.0 if pass_i == 0 else 6.0
			var ac := Color(0.2, 0.02, 0.06) if pass_i == 0 else Color(0.82 - 0.2 * soak, 0.16, 0.14)
			draw_line(sh, elbow, ac, wd)
			draw_line(elbow, hand, ac, wd)
			draw_rect(Rect2(elbow.x - wd * 0.5, elbow.y - wd * 0.5, wd, wd), ac)
			draw_rect(Rect2(sh.x - wd * 0.5, sh.y - wd * 0.5, wd, wd), ac)
		draw_rect(Rect2(hand.x - 5, hand.y - 5, 10, 9), Color(0.2, 0.02, 0.06))
		draw_rect(Rect2(hand.x - 4, hand.y - 4, 8, 7), Color(0.92, 0.22, 0.18))
	var fr := 5 if t < 0.9 else (7 if int(t * 12.0) % 2 == 0 else 3)
	if not ripped:
		var kp := Vector2(214, 150).lerp(Vector2(160, cy), up_a)
		if t < 0.5:
			kp.x += roundf(sin(t * 55.0) * 1.5)
		draw_set_transform(kp, -PI / 2.0 * up_a, Vector2(2, 2))
		draw_texture_rect_region(tex_kids, Rect2(-16, -16 - sep * 0.5, 32, 16), Rect2(fr * 32, row * 32, 32, 16))
		draw_texture_rect_region(tex_kids, Rect2(-16, sep * 0.5, 32, 16), Rect2(fr * 32, row * 32 + 16, 32, 16))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif burn < 1.0:
		var g := 1.0 - 0.88 * clampf(burn * 1.6, 0.0, 1.0)
		var mod := Color(g, g, g, 1.0 - clampf((burn - 0.45) / 0.55, 0.0, 1.0))
		for h in 2:
			var hp: Vector2 = hl if h == 0 else hr
			draw_set_transform(hp, -PI / 2.0 + (-0.35 if h == 0 else 0.35), Vector2(2, 2))
			draw_texture_rect_region(tex_kids, Rect2(-16, -8, 32, 16), Rect2(5 * 32, row * 32 + h * 16, 32, 16), mod)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if burn > 0.0:
				flame_row(hp + Vector2(0, 14), 34.0, 34.0 * sin(PI * burn), t * 1.4, float(h))
	if t > 3.9:
		var u2 := clampf((t - 3.9) / 1.4, 0.0, 1.0)
		for h in 2:
			var hp2: Vector2 = hl if h == 0 else hr
			for i in 22:
				var ax := sin(i * 7.3 + h) * 15.0 + sin(t * 3.0 + i) * 4.0
				var ay := -6.0 + u2 * (50.0 + i * 4.0)
				draw_rect(Rect2(roundf(hp2.x + ax), roundf(hp2.y + ay), 3 if i % 3 == 0 else 2, 3 if i % 3 == 0 else 2), Color(0.8, 0.8, 0.84, 1.0 - u2) if i % 2 == 0 else Color(0.55, 0.55, 0.6, 1.0 - u2))
	if laugh:
		var words := clampi(int((t - 2.35) / 0.28) + 1, 1, 3)
		var msg := "HA HA HA".substr(0, words * 3 - 1) + ("!" if words == 3 else "")
		txto(msg, 160 + roundf(sin(t * 40.0) * 2.0), 20, c_red if int(t * 10.0) % 2 == 0 else c_yellow, 2, 1, c_dark)


# The rage building, drawn over live play: red closing in from the edges, sparks
# streaming into him, flames along the bottom and a little roaring close-up.
func draw_rage_fx() -> void:
	var m: Kid = null
	for k in kids:
		if k.cls == MEPH and k.rage and up(k):
			m = k
	if m == null:
		return
	var t := rage_fx_t
	var build := clampf(t / 0.25, 0.0, 1.0) * clampf((3.0 - t) / 0.7, 0.0, 1.0)
	var inten := 0.22 + 0.78 * build
	if m.rage_t < 3.0:
		inten *= 0.5 + 0.5 * absf(sin(battle_t * 10.0))
	var pulse := 0.65 + 0.35 * sin(battle_t * 9.0)
	for i in 7:
		var a := inten * pulse * 0.2 * (7 - i) / 7.0
		var col := Color(0.95, 0.08, 0.04, a)
		draw_rect(Rect2(i * 3, 0, 3, HUD_Y), col)
		draw_rect(Rect2(W - (i + 1) * 3, 0, 3, HUD_Y), col)
		draw_rect(Rect2(0, i * 3, W, 3), col)
		draw_rect(Rect2(0, HUD_Y - (i + 1) * 3, W, 3), col)
	if build <= 0.0:
		return
	var ms := rproj(m.pos) + Vector2(0, -20)
	for i in 18:
		var ang := i * TAU / 18.0 + 0.2
		var frac := fmod(t * 1.7 + i * 0.19, 1.0)
		var d := Vector2(cos(ang), sin(ang) * 0.7)
		var r1 := lerpf(170.0, 16.0, frac)
		draw_line(ms + d * r1, ms + d * (r1 + 16.0), Color(1.0, 0.6, 0.15, build * frac), 1.0)
	flame_row(Vector2(160, HUD_Y), 320.0, 30.0 * build, battle_t, 0.0)
	# the close-up slides in on the side away from him
	var slide := clampf(t / 0.18, 0.0, 1.0) * clampf((2.5 - t) / 0.22, 0.0, 1.0)
	if slide > 0.0:
		var left := ms.x > 160.0
		var px := -86.0 + 90.0 * slide if left else W - 4.0 - 86.0 * slide + (1.0 - slide) * 4.0
		var py := 24.0
		box(Rect2(px, py, 82, 78), Color(0.25, 0.02, 0.04), c_yellow)
		var pc := Vector2(px + 41, py + 34)
		for i in 12:
			if i % 2 == 0:
				var d2 := Vector2.from_angle(i * TAU / 12.0 + t * 2.0)
				draw_line(pc + d2 * 10.0, pc + d2 * 30.0, Color(0.7, 0.1, 0.05), 3.0)
		var jit := Vector2(roundf(sin(t * 70.0) * 1.5), roundf(cos(t * 51.0) * 1.5))
		draw_texture_rect_region(tex_meph, Rect2(px + 5 + jit.x, py + 4 + jit.y, 72, 60), Rect2(7 * 64 + 14, 12, 24, 20))
		box(Rect2(px, py + 64, 82, 14), Color(0.1, 0.0, 0.02), c_yellow)
		txt("RAAAGH!", px + 41, py + 68, c_red if int(t * 14.0) % 2 == 0 else c_yellow, 1, 1)


# ------------------------------------------------------------------ the ending
func start_finale() -> void:
	screen = SC_FINALE
	scr_t = 0.0
	fin_landed = false
	fin_kills = 0
	fin_roar = false
	fin_stage = 0
	stains.clear()
	parts.clear()


func fin_x(j: int) -> float:
	return 160.0 - (team_n - 1) * 15.0 + j * 30.0


func fin_kill_t(i: int) -> float:
	return 3.45 + i * 0.22


# when the last of the squad is down
func fin_done() -> float:
	return fin_kill_t(team_n - 1) + 0.25


# when the title changes
func fin_turn() -> float:
	return fin_done() + 1.3


func finale_update(dt: float) -> void:
	update_parts(dt)
	if not meph_on:
		return
	var t := scr_t
	if not fin_landed and t >= 3.1:
		fin_landed = true
		shake_t = 0.45
		shake_amp = 4.0
		sfx("down")
	while fin_kills < team_n and t >= fin_kill_t(fin_kills):
		var j := team_n - 1 - fin_kills
		splatter(Vector2(fin_x(j), 156.0), Vector2(-1, -0.15).normalized())
		fin_kills += 1
		shake_t = 0.15
		shake_amp = 2.0
		sfx("slash")
	if not fin_roar and t >= fin_turn():
		fin_roar = true
		shake_t = 1.0
		shake_amp = 3.0
		sfx("meph")
	if fin_stage == 0 and t >= fin_turn() + 1.3:
		# the throne comes up through the ground
		fin_stage = 1
		shake_t = 1.4
		shake_amp = 2.0
		sfx("rumble")
	if fin_stage == 1 and t >= fin_turn() + 3.3:
		fin_stage = 2
		sfx("shing")
		sfx("laugh")


func add_stain(p: Vector2, size: int) -> void:
	if p.y >= HUD_Y - 1.0:
		return
	stains.append([p.round(), size, randf() < 0.35])
	if stains.size() > 2200:
		stains.pop_front()


func meph_steps(k: Kid, dir: Vector2, dt: float) -> void:
	k.step_t -= dt
	if k.step_t > 0.0 or sim:
		return
	k.step_t = 0.17
	var side := 1.0 if fires.size() % 2 == 0 else -1.0
	fires.append({"p": k.pos + dir.orthogonal() * side * 3.5, "t": 0.0})
	if fires.size() > 90:
		fires.pop_front()


func up(k: Kid) -> bool:
	return k.st != S_DOWN and k.st != S_OUT and k.st != S_BURN


# Live flames licking up off the blade. `at` is where his feet are drawn.
func sword_fire(at: Vector2, fr: int, face: float, sc: float, alpha: float = 1.0) -> void:
	if fr < 0 or fr > 7:
		return
	var q: Array = SWORD[fr]
	var a := Vector2(q[0] - 26, q[1] - 52)
	var b := Vector2(q[2] - 26, q[3] - 52)
	var t := Time.get_ticks_msec() / 1000.0
	for i in 9:
		var f := 0.22 + i * 0.1
		var p := a.lerp(b, f)
		var sp := at + Vector2(p.x * face, p.y) * sc
		var flick := absf(sin(t * 13.0 + i * 2.3)) * 0.6 + absf(sin(t * 7.7 + i * 1.1)) * 0.4
		var h := roundf((2.0 + 5.0 * flick) * sc)
		var sway := roundf(sin(t * 9.0 + i * 1.7) * sc)
		draw_rect(Rect2(roundf(sp.x - sc), roundf(sp.y - h * 0.55), 2.0 * sc, roundf(h * 0.55)), Color(0.95, 0.25, 0.05, 0.9 * alpha))
		draw_rect(Rect2(roundf(sp.x - sc + sway), roundf(sp.y - h), sc, roundf(h * 0.6)), Color(1.0, 0.6, 0.12, alpha))
		if i % 2 == 0:
			draw_rect(Rect2(roundf(sp.x + sway), roundf(sp.y - h * 0.7), sc, roundf(h * 0.35)), Color(1.0, 0.95, 0.5, alpha))
		# sparks
		var ph := fmod(t * (1.1 + i * 0.13) + i * 0.37, 1.0)
		if i % 3 == 0:
			draw_rect(Rect2(roundf(sp.x + sin(i * 5.0 + t * 4.0) * 3.0 * sc), roundf(sp.y - (6.0 + ph * 12.0) * sc), sc, sc), Color(1.0, 0.8, 0.3, (1.0 - ph) * alpha))


# ------------------------------------------------------------------ admin panel
func adm_items() -> Array:
	var onoff := func(b: bool) -> String: return "ON" if b else "OFF"
	var L := [
		["SUMMONING", "cut"],
		["SLAY: SAMURAI", "slay0"],
		["SLAY: RIFT AND HANDS", "slay1"],
		["SLAY: RIPPED IN HALF", "slay2"],
		["SLAY: LAST SNOWMAN", "slay3"],
		["SLAY: THE PIT", "slay4"],
		["SLAY: SNAKE EYES", "slay5"],
		["SLAY: FIREBALL", "slay6"],
		["SLAY: CHAIN AND HEART", "slay7"],
		["RAGE BUILD-UP", "rage"],
		["ENDING: NORMAL", "fin0"],
		["ENDING: MEPH", "fin1"],
		["WIN THIS FIGHT", "win"],
		["LOSE THIS FIGHT", "lose"],
		["TITLE SCREEN", "title"],
		["SWAP PET (CAT / DOG)", "pet"],
		["JAZZ: THE CLUB", "jz0"],
		["JAZZ: THE CLASS", "jz1"],
		["GARDEN: INTRO", "ga0"],
		["GARDEN: THE GAME", "ga1"],
	]
	var R := [
		["MEPH UNLOCKED: " + onoff.call(meph_on), "meph"],
		["SLAY CINEMATICS: " + ["28%", "ALWAYS", "NEVER"][adm_cine], "cine"],
		["HELLFIRE COOLDOWN: " + onoff.call(not adm_nocd), "nocd"],
		["SQUAD CAN BE HURT: " + onoff.call(not adm_god), "god"],
		["INSTINCTS: " + onoff.call(instincts), "inst"],
		["RASCALS PER SIDE: %d" % team_n, "size"],
		["HEAL SQUAD + RECHARGE", "heal"],
		["LEAVE ONE SNOWMAN", "snow"],
		["GO TO BATTLE 1", "lv0"],
		["GO TO BATTLE 2", "lv1"],
		["GO TO BATTLE 3", "lv2"],
		["GO TO BATTLE 4", "lv3"],
		["SHELTER: INTRO SCENE", "top"],
		["SHELTER: THE LEVEL", "shelter"],
		["SHELTER: BARRY'S SHRINE", "barry"],
		["VAMPIRE: INTRO", "ddp0"],
		["VAMPIRE: HIDE GAME", "ddp2"],
		["VAMPIRE: HIGH JUMP", "ddp5"],
		["GARDEN: THE BEDROOM", "ga5"],
	]
	var out := []
	for i in L.size():
		out.append([L[i][0], L[i][1], 0, i])
	for i in R.size():
		out.append([R[i][0], R[i][1], 1, i])
	return out


func adm_rect(it: Array) -> Rect2:
	return Rect2(8 + int(it[2]) * 156, 33 + int(it[3]) * 9, 148, 8)


func adm_meph() -> Kid:
	for k in kids:
		if k.cls == MEPH and up(k):
			return k
	return null


# make sure a live battle is running (with him in it, if asked)
func adm_battle(need_meph: bool) -> void:
	if need_meph:
		meph_on = true
	var ok := screen == SC_BATTLE and end_t < 0.0 and kids.size() > 0
	if ok and need_meph and (adm_meph() == null or nearest_foe(adm_meph()) == null):
		ok = false
	if not ok:
		start_battle()
	screen = SC_BATTLE
	paused = false


func adm_do(id: String) -> void:
	sfx("select")
	var close := true
	match id:
		"cut":
			if meph_on:
				enter_code()
			enter_code()
		"snow":
			adm_battle(true)
			var first := true
			for k in kids:
				if k.team == 1 and up(k):
					k.hp = 0
					k.has_goal = false
					k.st = S_DOWN if first else S_OUT
					first = false
		"slay0", "slay1", "slay2", "slay3", "slay4", "slay5", "slay6", "slay7":
			adm_battle(true)
			var m := adm_meph()
			var foe := nearest_foe(m)
			var keep := force_slay
			force_slay = int(id.substr(4))
			slay(foe, (foe.pos - m.pos).normalized())
			force_slay = keep
		"rage":
			adm_battle(true)
			var m2 := adm_meph()
			sel = m2
			m2.rage = false
			enrage(m2)
		"fin0":
			meph_on = false
			start_finale()
		"fin1":
			meph_on = true
			start_finale()
		"win", "lose":
			adm_battle(false)
			for k in kids:
				if k.team == (1 if id == "win" else 0) and up(k):
					k.hp = 0
					k.revives = 0
					k.st = S_OUT
		"pet":
			adm_battle(false)
			spawn_pet(1 - pet.kind if pet != null else 0)
		"title":
			screen = SC_TITLE
			scr_t = 0.0
		"ga0":
			start_gard(0)
		"ga1":
			start_gard(1)
		"ga5":
			start_gard(5)
		"jz0":
			start_jazz(0)
		"jz1":
			start_jazz(1)
		"ddp0":
			start_ddp(0)
		"ddp2":
			start_ddp(1)
		"ddp5":
			ddp_power = 3.0
			start_ddp(5)
		"barry":
			start_barry()
		"top":
			start_top()
		"shelter":
			start_shelter()
			sh_intro_t = 0.0
		"lv0", "lv1", "lv2", "lv3":
			shelter = false
			level = int(id.substr(2))
			start_battle()
		"meph":
			close = false
			if meph_on:
				enter_code()
			else:
				meph_on = true
				if screen == SC_BATTLE and end_t < 0.0:
					cut_return = screen
					finish_cut()
		"cine":
			close = false
			adm_cine = (adm_cine + 1) % 3
		"nocd":
			close = false
			adm_nocd = not adm_nocd
			for k in kids:
				k.hf_cd = 0.0
		"god":
			close = false
			adm_god = not adm_god
		"inst":
			close = false
			instincts = not instincts
		"size":
			close = false
			team_n = 2 + (team_n - 1) % 4
		"heal":
			close = false
			for k in kids:
				if k.team == 0:
					k.hp = k.maxhp
					k.hf_cd = 0.0
					k.cd = 0.0
					k.revives = 1
					k.slain = false
					k.ash = false
					k.gone = false
					if not up(k):
						k.st = S_IDLE
	if close:
		admin = false


func draw_admin() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.03, 0.1, 0.9))
	txto("ADMIN PANEL", 160, 4, c_yellow, 2, 1, c_dark)
	txt("CUT SCENES AND SCREENS", 82, 24, c_cyan, 1, 1)
	txt("SWITCHES AND TOOLS", 238, 24, c_cyan, 1, 1)
	for it: Array in adm_items():
		var r := adm_rect(it)
		var hot := r.has_point(mouse)
		box(r, Color(0.3, 0.32, 0.6) if hot else Color(0.14, 0.16, 0.34), c_yellow if hot else c_dark)
		txt(it[0], r.position.x + 4, r.position.y, c_yellow if hot else c_white)
	txt("TILDE OR ESC: CLOSE", 160, 215, c_white, 1, 1)


# ------------------------------------------------------------------ the neighborhood pet
func spawn_pet(kind: int) -> void:
	pet = null
	if sim:
		return
	pet = Pet.new()
	pet.kind = kind if kind >= 0 else randi() % 2
	for i in 30:
		pet.pos = clamp_field(unproj(Vector2(randf_range(60, 260), randf_range(60, 165))))
		if not in_wall(pet.pos):
			break
	pet.goal = pet.pos


func pet_update(dt: float) -> void:
	if pet == null:
		return
	var q := pet
	q.st_t += dt
	match q.st:
		0:
			var to := q.goal - q.pos
			if to.length() < 3.0:
				# sit a moment, then dash off somewhere new
				q.wait -= dt
				if q.wait <= 0.0:
					q.goal = clamp_field(q.pos + Vector2.from_angle(randf() * TAU) * randf_range(25.0, 85.0))
					if in_wall(q.goal):
						q.goal = q.pos
					q.wait = randf_range(0.3, 1.6)
			else:
				var step := to.normalized() * 50.0 * dt
				if in_wall(q.pos + step):
					q.goal = q.pos
				else:
					q.pos += step
					q.anim += dt
					q.face = 1 if xf.basis_xform(step).x >= 0.0 else -1
			for b in balls:
				if b.z < 12.0 and b.p.distance_squared_to(q.pos) < 49.0:
					balls.erase(b)
					splat(q.pos, 3.0, 12)
					sfx("woof" if q.kind == 1 else "meow")
					say(q.pos, "WOOF!" if q.kind == 1 else "MEOW!", c_white)
					q.st = 1
					q.st_t = 0.0
					break
		1:
			if q.st_t > 1.3:
				q.st = 2
				q.st_t = 0.0
		2:
			if randf() < 0.35:
				splat(q.pos + Vector2(randf_range(-4, 4), randf_range(-3, 3)), 4.0, 1)
			if q.st_t > 0.8:
				q.st = 0
				q.wait = 0.0
				q.goal = q.pos


# ------------------------------------------------------------------ hellfire
func start_spray(k: Kid) -> void:
	sh_alarm()
	k.st = S_SPRAY
	k.st_t = 0.0
	k.spray = HF_SPRAY
	k.hf_cd = 0.0 if adm_nocd else HF_COOL
	k.hf_drop = 0.0
	k.has_goal = false
	if is_manual(k):
		k.aim = mouse_w
	k.aim = spray_tip(k)
	sfx("fire")


# where the stream lands: the cursor, within his range
func spray_tip(k: Kid) -> Vector2:
	var to := k.aim - k.pos
	var l := to.length()
	if l < 0.1:
		to = Vector2(k.face * 14.0, 0)
	elif l < 14.0:
		to = to / l * 14.0
	elif l > 125.0:
		to = to / l * 125.0
	return k.pos + to


# the barrier piece under a point on the field, or an empty dictionary
func wall_at(w: Vector2) -> Dictionary:
	for d: Dictionary in wall_pieces:
		var r: Rect2 = d["r"]
		if r.has_point(w):
			return d
	return {}


# how far along a + d * t (t in 0..1) the segment first enters r; 1.0 if it never does
func seg_hit(a: Vector2, d: Vector2, r: Rect2) -> float:
	var t0 := 0.0
	var t1 := 1.0
	for ax in 2:
		var o: float = a[ax]
		var dd: float = d[ax]
		var lo: float = r.position[ax]
		var hi: float = r.end[ax]
		if absf(dd) < 0.0001:
			if o < lo or o > hi:
				return 1.0
		else:
			var ta := (lo - o) / dd
			var tb := (hi - o) / dd
			t0 = maxf(t0, minf(ta, tb))
			t1 = minf(t1, maxf(ta, tb))
			if t0 > t1:
				return 1.0
	return t0 if t0 > 0.0 else 1.0


func in_wall(w: Vector2) -> bool:
	for d: Dictionary in wall_pieces:
		var r: Rect2 = d["r"]
		if r.grow(2.0).has_point(w):
			return true
	return false


func spray_update(k: Kid, dt: float) -> void:
	if is_manual(k):
		# it lands where the cursor was when it started and only drifts slowly after that
		var want := k.aim
		k.aim = mouse_w
		var goal_p := spray_tip(k)
		k.aim = want.move_toward(goal_p, HF_TURN * dt)
	look(k, k.aim - k.pos)
	k.spray -= dt
	var tip := spray_tip(k)
	k.hf_drop -= dt
	if k.hf_drop <= 0.0:
		# the ground keeps burning where it has been sprayed
		k.hf_drop = 0.06
		var fpos := tip + Vector2(randf_range(-4, 4), randf_range(-4, 4))
		var fire := {"p": fpos, "t": 0.0, "team": k.team}
		var under := wall_at(fpos)
		if not under.is_empty():
			# it landed on a barrier: it burns on top of it
			fire["h"] = float(under["h"])
			fire["key"] = float(under["key"]) + 0.6
		hfires.append(fire)
		if hfires.size() > 140:
			hfires.pop_front()
	var seg := tip - k.pos
	for o in kids:
		if o.team == k.team or not (up(o) or o.st == S_DOWN) or o.st == S_CHEER:
			continue
		var u := clampf((o.pos - k.pos).dot(seg) / seg.length_squared(), 0.2, 1.0)
		if (k.pos + seg * u).distance_to(o.pos) <= 8.0 or o.pos.distance_to(tip) <= 12.0:
			ignite(o)
	if k.spray <= 0.0 or end_t >= 0.0:
		k.st = S_IDLE


func hellfire_update(dt: float) -> void:
	var i := hfires.size() - 1
	while i >= 0:
		var f: Dictionary = hfires[i]
		f["t"] += dt
		if f["t"] >= HF_LINGER:
			hfires.remove_at(i)
		else:
			for o in kids:
				if o.team != f["team"] and (up(o) or o.st == S_DOWN) and o.pos.distance_to(f["p"]) <= 8.0:
					ignite(o)
		i -= 1


func ignite(o: Kid) -> void:
	tally_kid(o, o.st == S_DOWN)
	tally("meph")
	tally("m_fire")
	o.hp = 0
	o.revives = 0
	o.st = S_BURN
	o.st_t = 0.0
	o.slain = true
	o.ash = true
	o.has_goal = false
	o.vel = Vector2.ZERO
	say(o.pos, "BURNING!", Color(1.0, 0.6, 0.15))
	sfx("hit")


func is_manual(k: Kid) -> bool:
	return k == sel and k.team == 0 and not autoplay


# ------------------------------------------------------------------ main loop
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if not demo_mouse:
		mouse = get_global_mouse_position()
	mouse_w = unproj(mouse)
	if admin:
		# everything holds still while the panel is up
		queue_redraw()
		return
	scr_t += dt
	if screen == SC_INTRO:
		if scr_t > 0.9 and not went:
			went = true
			sfx("go")
		if scr_t > 1.7:
			screen = SC_BATTLE
			scr_t = 0.0
	elif screen == SC_BATTLE and not paused:
		battle_update(dt)
	elif screen == SC_CUT:
		cut_t += dt
		if cut_t > 3.5 and not cut_roared:
			cut_roared = true
			sfx("meph")
		if cut_t >= CUT_END:
			finish_cut()
	elif screen == SC_FINALE:
		finale_update(dt)
	elif screen == SC_SLAY:
		slay_update(dt)
	elif screen == SC_TOP:
		top_update(dt)
	elif screen == SC_DDP:
		ddp_update(dt)
	elif screen == SC_JAZZ:
		jz_update(dt)
	elif screen == SC_GARD:
		ga_update(dt)
	elif screen == SC_BARRY:
		var bw := barry_t
		barry_t += dt
		if bw < 11.2 and barry_t >= 11.2:
			sfx("beat")
		if bw < 12.0 and barry_t >= 12.0:
			sfx("gasp")
		if barry_t >= 19.0:
			screen = SC_TITLE
			scr_t = 0.0
	notice_t = maxf(0.0, notice_t - dt)
	# with him summoned, the title screen sometimes slips: checked every 7-10 s, 40% of the time
	if screen == SC_TITLE and meph_on:
		glitch_next -= dt
		if glitch_next <= 0.0:
			glitch_next = randf_range(7.0, 10.0)
			if randf() < 0.4:
				# half of them are cut off almost at once, the rest run the full length
				glitch_t = randf_range(0.12, 0.28) if randf() < 0.5 else randf_range(0.5, 0.85)
				sfx("demon")
				demon_pl = null
				for pl in players:
					if pl.playing and pl.stream == snd["demon"]:
						demon_pl = pl
	var was_glitch := glitch_t > 0.0
	glitch_t = maxf(0.0, glitch_t - dt)
	if was_glitch and (glitch_t <= 0.0 or screen != SC_TITLE):
		# the sound stops dead when the picture snaps back
		glitch_t = 0.0
		if demon_pl != null and demon_pl.stream == snd["demon"]:
			demon_pl.stop()
		demon_pl = null
	var slipping := glitch_t > 0.0 and screen == SC_TITLE
	# dragged down more than an octave and a half, and wobbling
	music.pitch_scale = 0.3 + 0.05 * sin(scr_t * 37.0) if slipping else 1.0
	if slipping:
		shake_t = maxf(shake_t, 0.05)
		shake_amp = 3.0
	shake_t = maxf(0.0, shake_t - dt)
	if shake_t > 0.0 and not sim:
		position = Vector2(roundf(sin(scr_t * 83.0) * shake_amp), roundf(cos(scr_t * 61.0) * shake_amp))
	else:
		position = Vector2.ZERO
	if screen == SC_GARD and ga_stage == 0:
		var cam := ga_cam()
		var gz: float = cam[0]
		var gf: Vector2 = cam[1]
		scale = Vector2(gz, gz)
		position = Vector2(160, 112) - gf * gz
	elif screen == SC_JAZZ and jz_stage == 4 and jz_t >= 4.5 and jz_t < 6.5:
		# from the studio door, back until head office is in the picture
		var je := smoothstep(5.1, 6.5, jz_t)
		var jzz := lerpf(3.0, 1.0, je)
		scale = Vector2(jzz, jzz)
		position = Vector2(160, 112) - Vector2(62, 152).lerp(Vector2(160, 112), je) * jzz
	elif screen == SC_BARRY and barry_t < 3.0:
		# close on the big portrait, then back until the whole shrine is in view
		var ze := smoothstep(0.8, 3.0, barry_t)
		var zz := lerpf(4.0, 1.0, ze)
		scale = Vector2(zz, zz)
		position = Vector2(160, 112) - Vector2(160, 90).lerp(Vector2(160, 112), ze) * zz
	else:
		scale = Vector2.ONE
	queue_redraw()


func battle_update(dt: float) -> void:
	battle_t += dt
	rage_fx_t += dt
	if sel == null or not up(sel):
		pick_next()
	if shot_mode == "aim" and sel != null:
		sel.st = S_CHARGE
		sel.charge = 0.7
	if shelter:
		shelter_update(dt)
		if sh_intro_t > 0.0:
			armed = false
	if end_t < 0.0 and sel != null and up(sel) and not autoplay and armed:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if sel.cls == MEPH:
				# a quick click swings the sword (on release); holding breathes hellfire
				hold_t += dt
				if hold_t >= 0.22 and sel.st == S_IDLE and sel.hf_cd <= 0.0:
					start_spray(sel)
					armed = false
			elif sel.cls == KNIGHT:
				pass  # the sword swings when the button comes back up
			elif (sel.st == S_IDLE or sel.st == S_REVIVE) and sel.cd <= 0.0:
				sel.st_t = 0.0
				sel.has_goal = false
				sel.st = S_CHARGE
				sel.charge = 0.0
		else:
			armed = false
	for k in kids:
		update_kid(k, dt)
		blood_steps(k, dt)
	hellfire_update(dt)
	pet_update(dt)
	snakes_update(dt)
	separate()
	revive_pass(dt)
	update_balls(dt)
	update_parts(dt)
	var i := texts.size() - 1
	while i >= 0:
		texts[i]["t"] += dt
		if texts[i]["t"] > 0.9:
			texts.remove_at(i)
		i -= 1
	i = pings.size() - 1
	while i >= 0:
		pings[i]["t"] += dt
		if pings[i]["t"] > 0.5:
			pings.remove_at(i)
		i -= 1
	i = fires.size() - 1
	while i >= 0:
		fires[i]["t"] += dt
		if fires[i]["t"] > 6.0:
			fires.remove_at(i)
		i -= 1
	check_end(dt)


func pick_next() -> void:
	var start := sel.slot if sel != null else -1
	for i in range(1, my_n() + 1):
		var s := (start + i) % my_n()
		for k in kids:
			if k.team == 0 and k.slot == s and up(k):
				change_sel(k)
				return


func change_sel(k: Kid) -> void:
	if sel != null and sel != k:
		if sel.st == S_CHARGE:
			sel.st = S_IDLE
		# the kid you just left stays put for a moment before acting on its own
		sel.order_t = maxf(sel.order_t, 4.0)
	sel = k


func key_dir() -> Vector2:
	var d := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		d.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		d.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		d.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		d.y += 1.0
	if d == Vector2.ZERO:
		return d
	return xfi.basis_xform(d).normalized()


func look(k: Kid, dir: Vector2) -> void:
	var sd := xf.basis_xform(dir)
	var l := sd.length()
	if l < 0.001:
		return
	if absf(sd.x) > 0.2 * l:
		k.face = 1 if sd.x > 0.0 else -1
	k.away = sd.y < -0.12 * l


func update_kid(k: Kid, dt: float) -> void:
	k.cd = maxf(0.0, k.cd - dt)
	k.flash = maxf(0.0, k.flash - dt)
	k.order_t = maxf(0.0, k.order_t - dt)
	k.since_throw += dt
	k.hf_cd = maxf(0.0, k.hf_cd - dt)
	if k.rage:
		k.rage_t -= dt
		if k.rage_t <= 0.0:
			k.rage = false
			k.misses = 0
	k.st_t += dt
	k.moving = false
	var prev := k.pos
	if k.st == S_REVIVE:
		k.st = S_IDLE
	var c: Dictionary = CLS[k.cls]
	match k.st:
		S_DOWN, S_OUT:
			k.vel = Vector2.ZERO
			return
		S_BURN:
			# rolling around on fire, then nothing but ash
			k.vel = Vector2.ZERO
			if k.st_t >= 1.8:
				k.st = S_OUT
				if not sim:
					ash_puff(k.pos, 0.6)
			return
		S_SPRAY:
			spray_update(k, dt)
		S_CHEER:
			k.anim += dt
			return
		S_HIT:
			k.pos = collide(k, k.pos + k.kb * dt * 8.0, dt)
			k.kb *= maxf(0.0, 1.0 - dt * 10.0)
			if k.st_t > 0.3:
				k.st = S_IDLE
		S_WINDUP:
			if k.cls == MEPH:
				if k.st_t >= 0.16:
					meph_slash(k)
					k.st = S_THROW
					k.st_t = 0.0
			elif is_person(k):
				if k.st_t >= 0.18:
					person_stab(k)
					k.st = S_THROW
					k.st_t = 0.0
			elif k.cls == KNIGHT:
				if k.st_t >= 0.1:
					knight_slash(k)
					k.st = S_THROW
					k.st_t = 0.0
			elif k.st_t >= 0.2:
				spawn_ball(k, k.aim)
				k.st = S_THROW
				k.st_t = 0.0
		S_THROW:
			if k.st_t >= (0.32 if k.cls == MEPH else 0.2):
				k.st = S_IDLE
		S_CHARGE:
			k.charge = minf(1.0, k.charge + dt / float(c["charge"]))
			look(k, mouse_w - k.pos)
		S_IDLE:
			var dir := Vector2.ZERO
			if end_t >= 0.0:
				pass
			elif is_manual(k):
				dir = key_dir()
				if dir != Vector2.ZERO:
					k.has_goal = false
			elif k.team == 1 or autoplay:
				ai(k, dt, true)
			elif instincts:
				# a direct order from the player wins over the kid's own ideas
				ai(k, dt, k.order_t <= 0.0)
			if k.st == S_IDLE:
				if dir == Vector2.ZERO and k.has_goal:
					var to := k.goal - k.pos
					if to.length() < 2.0:
						k.has_goal = false
					else:
						dir = to.normalized()
				if dir != Vector2.ZERO:
					var want := dir * float(c["speed"]) * (1.25 if k.rage else 1.0)
					# on the pond you take a moment to get going, and to turn
					k.slide = k.slide.lerp(want, 1.0 - exp(-4.0 * dt)) if on_ice(k.pos) else want
					k.pos = collide(k, k.pos + k.slide * dt, dt)
					k.moving = true
					k.anim += dt
					look(k, dir)
					if k.cls == MEPH:
						meph_steps(k, dir, dt)
				else:
					var f := nearest_foe(k)
					if f != null:
						look(k, f.pos - k.pos)
	if not k.moving:
		# ...and you keep gliding a little after you stop
		if on_ice(k.pos) and k.slide.length() > 3.0:
			k.pos = collide(k, k.pos + k.slide * dt, dt)
			k.slide *= exp(-3.0 * dt)
		else:
			k.slide = Vector2.ZERO
	k.vel = (k.pos - prev) / dt
	if k.has_goal and k.st == S_IDLE:
		if k.vel.length() < 6.0:
			k.stuck += dt
			if k.stuck > 0.7:
				k.has_goal = false
		else:
			k.stuck = 0.0


# the frozen pond (same oval the background is painted with in tools/gen_assets.py)
func on_ice(w: Vector2) -> bool:
	if shelter or int(LEVELS[level]["bg"]) != 2:
		return false
	var d := Vector2((w.x - 130.0) / 50.0, (w.y - 119.0) / 36.0)
	return d.length_squared() < 1.0


func clamp_field(w: Vector2) -> Vector2:
	if w.y < 6.0:
		w.y = 6.0
	var s := xf * w
	s.x = clampf(s.x, 8.0, W - 8.0)
	s.y = clampf(s.y, 26.0, 186.0)
	return xfi * s


func push_out(p: Vector2, grow: float) -> Vector2:
	for o in obstacles:
		var r := o.wr.grow(grow)
		if r.has_point(p):
			var dl := p.x - r.position.x
			var dr := r.end.x - p.x
			var du := p.y - r.position.y
			var dd := r.end.y - p.y
			var m := minf(minf(dl, dr), minf(du, dd))
			if m == dl:
				p.x = r.position.x
			elif m == dr:
				p.x = r.end.x
			elif m == du:
				p.y = r.position.y
			else:
				p.y = r.end.y
	return p


func collide(k: Kid, p: Vector2, dt: float) -> Vector2:
	p = clamp_field(p)
	var spd: float = float(CLS[k.cls]["speed"]) * dt * 0.8
	for o in obstacles:
		var r := o.wr.grow(3.0)
		if not r.has_point(p):
			continue
		var dl := p.x - r.position.x
		var dr := r.end.x - p.x
		var du := p.y - r.position.y
		var dd := r.end.y - p.y
		var m := minf(minf(dl, dr), minf(du, dd))
		if m == dl or m == dr:
			p.x = r.position.x if m == dl else r.end.x
			if k.has_goal and k.st == S_IDLE:
				var dy := k.goal.y - p.y
				var s := signf(dy) if absf(dy) > 3.0 else (-1.0 if p.y < r.get_center().y else 1.0)
				p.y += s * spd
		else:
			p.y = r.position.y if m == du else r.end.y
			if k.has_goal and k.st == S_IDLE:
				var dx := k.goal.x - p.x
				var s2 := signf(dx) if absf(dx) > 3.0 else (-1.0 if p.x < r.get_center().x else 1.0)
				p.x += s2 * spd
	return clamp_field(p)


func set_goal(k: Kid, p: Vector2) -> void:
	k.goal = clamp_field(push_out(clamp_field(p), 4.0))
	k.has_goal = true
	k.stuck = 0.0


func separate() -> void:
	for i in kids.size():
		var a := kids[i]
		if not up(a):
			continue
		for j in range(i + 1, kids.size()):
			var b := kids[j]
			if not up(b):
				continue
			var d := a.pos - b.pos
			var l := d.length()
			if l < 11.0:
				if l < 0.01:
					d = Vector2(1, 0)
					l = 1.0
				var push := d / l * (11.0 - l) * 0.5
				a.pos = clamp_field(a.pos + push)
				b.pos = clamp_field(b.pos - push)


func nearest_foe(k: Kid) -> Kid:
	var best: Kid = null
	var bd := 1e9
	for o in kids:
		if o.team != k.team and up(o):
			var d := k.pos.distance_squared_to(o.pos)
			if d < bd:
				bd = d
				best = o
	return best


func nearest_downed_mate(k: Kid) -> Kid:
	var best: Kid = null
	var bd := 1e9
	for o in kids:
		if o.team == k.team and o.st == S_DOWN:
			var d := k.pos.distance_squared_to(o.pos)
			if d < bd:
				bd = d
				best = o
	return best


func clear_shot(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 5.0) + 1
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		for o in obstacles:
			if o.h >= 12.0 and o.wr.has_point(p):
				return false
	return true


# ------------------------------------------------------------------ kid brains
# free = the kid may choose where to stand; throwing happens either way.
func ai(k: Kid, dt: float, free: bool) -> void:
	if is_person(k):
		person_ai(k, dt)
		return
	if shelter and not sh_hostile and not (autoplay and k.cls == MEPH and sh_intro_t <= 0.0):
		# nobody starts it but him
		return
	var c: Dictionary = CLS[k.cls]
	var foe := nearest_foe(k)
	if foe == null and k.cls == MEPH:
		# nobody left standing: finish off the snowmen
		var bd := 1e9
		for o in kids:
			if o.team != k.team and o.st == S_DOWN and k.pos.distance_squared_to(o.pos) < bd:
				bd = k.pos.distance_squared_to(o.pos)
				foe = o
	if foe == null:
		return
	if k.cls == MEPH:
		# no cover, no angles: walk at the nearest one and swing
		var md := k.pos.distance_to(foe.pos)
		if k.cd <= 0.0 and md <= 22.0 * reach(k):
			k.aim = foe.pos
			k.st = S_WINDUP
			k.st_t = 0.0
			look(k, foe.pos - k.pos)
		elif free and md > 14.0:
			set_goal(k, foe.pos - (foe.pos - k.pos).normalized() * 12.0)
		return
	if k.cls == KNIGHT:
		# a brawler: straight in, and keep swinging
		var kd := k.pos.distance_to(foe.pos)
		if k.cd <= 0.0 and kd <= 17.0:
			k.aim = foe.pos
			k.st = S_WINDUP
			k.st_t = 0.0
			look(k, foe.pos - k.pos)
		elif free and kd > 11.0:
			set_goal(k, foe.pos - (foe.pos - k.pos).normalized() * 9.0)
		return
	var sk := skill if k.team == 1 else 0.55
	var rng: float = c["range"]
	var lob: bool = float(c["splash"]) > 0.0
	var d := k.pos.distance_to(foe.pos)
	if k.cd <= 0.0 and not k.reviving and d <= rng * 0.96:
		if lob or clear_shot(k.pos, foe.pos):
			var lead := foe.vel * (d / float(c["bspeed"])) * sk
			var err := lerpf(30.0, 11.0, sk) * (0.4 + d / 120.0)
			var a := foe.pos + lead + Vector2(randf_range(-err, err), randf_range(-err, err))
			if not lob:
				a += (a - k.pos).normalized() * 14.0
			k.aim = a
			k.st = S_WINDUP
			k.st_t = 0.0
			look(k, a - k.pos)
			return
	k.think -= dt
	if k.think > 0.0 or not free:
		return
	k.think = randf_range(0.4, 0.8)
	var dn := nearest_downed_mate(k)
	if dn != null:
		var dd := k.pos.distance_to(dn.pos)
		if k.cls == COCOA or dd < 60.0:
			if dd > 10.0:
				set_goal(k, dn.pos + Vector2(8.0 if k.pos.x > dn.pos.x else -8.0, 1.0))
			else:
				k.has_goal = false
			return
	if k.team == 0 or skill >= 0.6:
		smart_move(k, foe)
		return
	var dir := (foe.pos - k.pos).normalized()
	if d > rng * 0.85:
		set_goal(k, k.pos + dir * (d - rng * 0.7) + Vector2(0, randf_range(-14, 14)))
	elif not lob and not clear_shot(k.pos, foe.pos):
		set_goal(k, k.pos + dir.orthogonal() * (1.0 if randf() < 0.5 else -1.0) * randf_range(16, 30))
	elif d < rng * 0.35 and k.cls != 2 and k.cls != 3:
		set_goal(k, k.pos - dir * 26.0)
	elif randf() < 0.4:
		set_goal(k, k.pos + Vector2(randf_range(-20, 20), randf_range(-20, 20)))


# Scores a standing spot: wants a throwing angle on the target while staying
# hidden behind walls and trees from everyone else, without bunching up.
func spot_score(k: Kid, p: Vector2, foe: Kid) -> float:
	var c: Dictionary = CLS[k.cls]
	var rng: float = c["range"]
	var lob: bool = float(c["splash"]) > 0.0
	var d := p.distance_to(foe.pos)
	var s := 0.0
	if d > rng * 0.9:
		s -= (d - rng * 0.9) * 0.08
	elif d < rng * 0.4 and k.cls != 2 and k.cls != 3:
		s -= (rng * 0.4 - d) * 0.06
	else:
		s += 2.0
	if d <= rng * 0.95 and (lob or clear_shot(p, foe.pos)):
		s += 3.0
	var cover := 2.2 if k.hp * 2 <= k.maxhp else 1.2
	if k.since_throw > 6.0:
		cover *= 0.2
	for o in kids:
		if o.team == k.team or not up(o) or o.cls == LOBBER:
			continue
		if o == foe and not lob:
			continue
		if not clear_shot(o.pos, p):
			s += cover
	for m in kids:
		if m.team == k.team and m != k and up(m) and m.pos.distance_to(p) < 20.0:
			s -= 2.0
	s -= k.pos.distance_to(p) * 0.03
	return s


func smart_move(k: Kid, foe: Kid) -> void:
	var best := spot_score(k, k.pos, foe) + 0.8
	var bp := k.pos
	var found := false
	var cands: Array[Vector2] = []
	if k.has_goal:
		cands.append(k.goal)
	for i in 9:
		cands.append(k.pos + Vector2.from_angle(randf() * TAU) * randf_range(14.0, 60.0))
	for o in obstacles:
		if o.h < 12.0:
			continue
		var cen := o.wr.get_center()
		if cen.distance_to(k.pos) > 120.0:
			continue
		var off := (cen - foe.pos).normalized()
		var reach := o.wr.size.x * 0.5 * absf(off.x) + o.wr.size.y * 0.5 * absf(off.y) + 8.0
		cands.append(cen + off * reach)
		cands.append(cen + off * reach + off.orthogonal() * 10.0)
		cands.append(cen + off * reach - off.orthogonal() * 10.0)
	for p in cands:
		var q := clamp_field(p)
		if push_out(q, 3.0) != q:
			continue
		var s := spot_score(k, q, foe)
		if s > best:
			best = s
			bp = q
			found = true
	if found:
		set_goal(k, bp)
	elif k.has_goal:
		k.has_goal = false


# ------------------------------------------------------------------ throwing
func manual_target(k: Kid) -> Vector2:
	var dir := mouse_w - k.pos
	if dir.length() < 1.0:
		dir = Vector2(k.face, 0)
	return k.pos + dir.normalized() * lerpf(24.0, float(CLS[k.cls]["range"]), k.charge)


func spawn_ball(k: Kid, target: Vector2) -> void:
	sh_alarm()
	var c: Dictionary = CLS[k.cls]
	var from := k.pos
	var rng: float = c["range"]
	var d := clampf(from.distance_to(target), 16.0, rng)
	var dir := (target - from).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(k.face, 0)
	var b := Ball.new()
	b.a = from + dir * 4.0
	b.b = from + dir * d
	b.p = b.a
	b.dur = d / float(c["bspeed"])
	b.team = k.team
	b.cls = k.cls
	b.arc = float(c["arc"])
	if float(c["splash"]) > 0.0:
		b.arc *= 0.35 + 0.65 * d / rng
	b.z = 11.0
	balls.append(b)
	var mult := 1.0
	if not is_manual(k):
		mult = lerpf(2.8, 1.7, skill) if k.team == 1 else 1.9
	k.cd = float(c["cd"]) * mult
	k.since_throw = 0.0
	sfx("throw")


func update_balls(dt: float) -> void:
	var i := balls.size() - 1
	while i >= 0:
		var b := balls[i]
		i -= 1
		b.t += dt / b.dur
		var t := minf(b.t, 1.0)
		b.p = b.a.lerp(b.b, t)
		b.z = 11.0 * (1.0 - t) + b.arc * 4.0 * t * (1.0 - t)
		var c: Dictionary = CLS[b.cls]
		var dead := false
		for o in obstacles:
			if b.z < o.h and o.wr.has_point(b.p):
				splat(b.p, b.z, 5)
				sfx("splat")
				dead = true
				break
		var splash: float = c["splash"]
		if not dead and splash <= 0.0:
			for k in kids:
				if k.team == b.team or not up(k) or k.st == S_CHEER:
					continue
				var rr := 10.0 if k.cls == MEPH else (8.0 if k.cls == 3 else 6.5)
				if k.pos.distance_squared_to(b.p) < rr * rr and b.z < 20.0:
					hit(k, b, int(c["dmg"]))
					dead = true
					break
		if not dead and b.t >= 1.0:
			dead = true
			sfx("splat")
			if splash > 0.0:
				splat(b.p, 0.0, 14)
				pings.append({"p": b.p, "t": 0.0, "r": splash, "c": c_white})
				for k in kids:
					if k.team == b.team or not up(k) or k.st == S_CHEER:
						continue
					var d2 := k.pos.distance_squared_to(b.p)
					if d2 < splash * splash:
						hit(k, b, 2 if d2 < 49.0 else 1)
			else:
				splat(b.p, 0.0, 4)
		if dead:
			balls.erase(b)


func splat(p: Vector2, z: float, n: int) -> void:
	if sim:
		return
	var s := proj(p)
	for i in n:
		var q := Part.new()
		q.p = s
		q.z = z + 1.0
		q.v = Vector2(randf_range(-28, 28), randf_range(-14, 14))
		q.vz = randf_range(25, 75)
		q.life = randf_range(0.25, 0.5)
		q.s = 2 if randf() < 0.4 else 1
		q.col = c_white if randf() < 0.7 else Color(0.78, 0.87, 1.0)
		parts.append(q)


func hit(k: Kid, b: Ball, dmg: int) -> void:
	if adm_god and k.team == 0:
		return
	k.hp -= dmg
	k.flash = 0.25
	k.kb = (b.b - b.a).normalized() * float(CLS[b.cls]["kb"])
	k.charge = 0.0
	splat(k.pos, 12.0, 7)
	if k.hp <= 0:
		k.hp = 0
		if k.team == 1:
			tally_kid(k, false)
			tally("m_ssword" if b.cls == KNIGHT else "m_ball")
		k.has_goal = false
		k.rev_prog = 0.0
		if k.revives > 0:
			k.st = S_DOWN
			say(k.pos, "FROZEN!", c_blue if k.team == 1 else c_red)
		else:
			k.st = S_OUT
			say(k.pos, "OUT!", c_white)
		sfx("down")
	elif k.cls == MEPH:
		# snowballs hurt him but never stagger him
		sfx("hit")
	else:
		k.st = S_HIT
		k.st_t = 0.0
		sfx("hit")
		if randf() < 0.45:
			say(k.pos, HIT_WORDS[randi() % HIT_WORDS.size()], c_yellow)


func say(p: Vector2, s: String, col: Color) -> void:
	if not sim:
		texts.append({"p": proj(p) + Vector2(0, -30), "t": 0.0, "s": s, "c": col})


func revive_pass(dt: float) -> void:
	for k in kids:
		k.reviving = false
	for d in kids:
		if d.st != S_DOWN:
			continue
		var helped := false
		for k in kids:
			if k.team != d.team or k.cls == MEPH or k.st != S_IDLE or k.moving or k.pos.distance_to(d.pos) > 14.0:
				continue
			k.st = S_REVIVE
			k.reviving = true
			look(k, d.pos - k.pos)
			d.rev_prog += dt / (1.0 if k.cls == COCOA else 3.0)
			helped = true
			if d.rev_prog >= 1.0:
				d.st = S_IDLE
				d.st_t = 0.0
				d.revives -= 1
				d.hp = d.maxhp if k.cls == COCOA else (d.maxhp + 1) / 2
				d.cd = 0.5
				d.order_t = 0.0
				say(d.pos, "BACK IN!", c_green)
				sfx("revive")
				break
		if not helped:
			d.rev_prog = maxf(0.0, d.rev_prog - dt * 0.25)


func check_end(dt: float) -> void:
	if screen == SC_SLAY:
		return
	if end_t >= 0.0:
		end_t += dt
		if end_t > 2.2 and screen == SC_BATTLE:
			screen = SC_RESULT
			scr_t = 0.0
		return
	var mine := 0
	var theirs := 0
	for k in kids:
		if up(k):
			if k.team == 0:
				mine += 1
			else:
				theirs += 1
	mercy = false
	if mine > 0 and theirs > 0:
		return
	if shelter and mine > 0 and sh_wave > 0:
		# more are on their way in
		sh_next = minf(sh_next, 1.2)
		return
	if mine > 0:
		# while he is on the field a frozen enemy is not a beaten one
		var m_up := false
		var snow := false
		for k in kids:
			if k.team == 0 and k.cls == MEPH and up(k):
				m_up = true
			if k.team == 1 and k.st == S_DOWN:
				snow = true
		if m_up and snow:
			mercy_t += dt
			# with nobody at the controls (demo and test fights) he gets 10 seconds to finish the job
			if not (autoplay and mercy_t > 10.0):
				mercy = true
				return
	result = 1 if theirs == 0 else -1
	if result > 0 and not sim:
		run["won"] = int(run.get("won", 0)) + 1
	end_t = 0.0
	armed = false
	for k in kids:
		if up(k):
			k.st = S_CHEER
			k.away = false
			k.has_goal = false
	sfx("win" if result > 0 else "lose")


# ------------------------------------------------------------------ input
func _unhandled_input(ev: InputEvent) -> void:
	if admin:
		if ev is InputEventKey and ev.pressed and not ev.echo:
			if ev.keycode == KEY_ESCAPE or ev.keycode == KEY_QUOTELEFT or ev.keycode == KEY_ASCIITILDE or ev.physical_keycode == KEY_QUOTELEFT:
				admin = false
		elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			for it: Array in adm_items():
				if adm_rect(it).has_point(mouse):
					adm_do(it[1])
					break
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key: int = ev.keycode
		var now := Time.get_ticks_msec() / 1000.0
		var tilde: bool = key == KEY_QUOTELEFT or key == KEY_ASCIITILDE or ev.physical_keycode == KEY_QUOTELEFT
		if tilde:
			adm_n = 0
			adm_t = now
			return
		if key == KEY_6 and not ev.ctrl_pressed and code_n == 0 and (Input.is_physical_key_pressed(KEY_QUOTELEFT) or now - adm_t < 2.5):
			# tilde, then 6 6 6: the admin panel
			adm_n += 1
			adm_t = now
			if adm_n >= 3:
				adm_n = 0
				adm_t = -99.0
				admin = true
				armed = false
				sfx("select")
			return
		if key == KEY_6 and screen != SC_CUT and (ev.ctrl_pressed or (code_n > 0 and now - code_t < 2.5)):
			# secret: Ctrl+6, then 6, 6
			if now - code_t > 2.5:
				code_n = 0
			code_n += 1
			code_t = now
			if code_n >= 3:
				code_n = 0
				enter_code()
			return
		if screen == SC_DDP:
			ddp_key(key)
			return
		if screen == SC_FINALE and meph_on and scr_t > fin_turn() + 3.0:
			# secret: Ctrl+D, then D, P
			var dwant: int = [KEY_D, KEY_D, KEY_P][ddp_n]
			if key == dwant and (ddp_n > 0 or ev.ctrl_pressed) and (ddp_n == 0 or now - ddp_key_t < 2.5):
				ddp_n += 1
				ddp_key_t = now
				if ddp_n >= 3:
					ddp_n = 0
					start_ddp(0)
				return
			if key != KEY_CTRL:
				ddp_n = 0
		if screen == SC_JAZZ:
			jz_key(key)
			return
		if screen == SC_GARD:
			ga_keydown(key)
			return
		if screen == SC_FINALE and meph_on and scr_t > fin_turn() + 3.0:
			# secret: Ctrl+A, then P
			var gwant: int = [KEY_A, KEY_P][ga_n]
			if key == gwant and (ga_n > 0 or ev.ctrl_pressed) and (ga_n == 0 or now - ga_key_t < 2.5):
				ga_n += 1
				ga_key_t = now
				if ga_n >= 2:
					ga_n = 0
					start_gard(0)
				return
			if key != KEY_CTRL:
				ga_n = 0
		if screen == SC_FINALE and meph_on and scr_t > fin_turn() + 3.0:
			# secret: Ctrl+H, then P
			var jwant: int = [KEY_H, KEY_P][jz_n]
			if key == jwant and (jz_n > 0 or ev.ctrl_pressed) and (jz_n == 0 or now - jz_key_t < 2.5):
				jz_n += 1
				jz_key_t = now
				if jz_n >= 2:
					jz_n = 0
					start_jazz(0)
				return
			if key != KEY_CTRL:
				jz_n = 0
		if screen == SC_FINALE and meph_on and scr_t > fin_turn() + 3.0:
			# secret: Ctrl+T, then O, P
			var want: int = [KEY_T, KEY_O, KEY_P][top_n]
			if key == want and (top_n > 0 or ev.ctrl_pressed) and (top_n == 0 or now - top_t < 2.5):
				top_n += 1
				top_t = now
				if top_n >= 3:
					top_n = 0
					start_top()
				return
			if key != KEY_CTRL:
				top_n = 0
		if screen == SC_TOP:
			if top_time > 0.5:
				start_shelter()
			return
		if screen == SC_CUT:
			if cut_t > 0.8:
				cut_t = maxf(cut_t, CUT_END - 0.45)
			return
		if screen == SC_SLAY:
			return
		if key == KEY_F11 or (key == KEY_ENTER and ev.alt_pressed):
			var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif key == KEY_M:
			muted = not muted
			if muted:
				music.stop()
			else:
				music.play()
		elif key == KEY_TAB and screen == SC_TITLE and (meph_on or stats_on):
			stats_on = not stats_on
		elif key == KEY_ESCAPE or key == KEY_P:
			if screen == SC_BATTLE:
				paused = not paused
			elif screen != SC_TITLE:
				screen = SC_TITLE
				scr_t = 0.0
		elif key == KEY_Q and paused:
			paused = false
			screen = SC_TITLE
			scr_t = 0.0
		elif key == KEY_R and paused:
			start_battle()
		elif key == KEY_SPACE and (screen == SC_BATTLE or screen == SC_SQUAD or screen == SC_INTRO):
			toggle_instincts()
		elif key == KEY_ENTER or key == KEY_SPACE:
			if screen != SC_BATTLE and screen != SC_SQUAD:
				press_left()
		elif screen == SC_SQUAD:
			if key >= KEY_2 and key <= KEY_5:
				team_n = key - KEY_0
				sfx("select")
		elif screen == SC_BATTLE and not paused:
			if key >= KEY_1 and key <= KEY_6:
				select_slot(key - KEY_1)
			elif key == KEY_TAB:
				pick_next()
				sfx("select")
	elif ev is InputEventMouseButton:
		if ev.pressed:
			if ev.button_index == MOUSE_BUTTON_LEFT:
				press_left()
			elif ev.button_index == MOUSE_BUTTON_RIGHT:
				press_right(ev.shift_pressed)
			elif ev.button_index == MOUSE_BUTTON_MIDDLE:
				press_right(true)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			release_left()


func toggle_instincts() -> void:
	instincts = not instincts
	sfx("order" if instincts else "select")
	if screen == SC_BATTLE:
		texts.append({"p": Vector2(160, 60), "t": 0.0, "s": "INSTINCTS ON" if instincts else "INSTINCTS OFF - YOU CALL EVERY MOVE", "c": c_green if instincts else c_yellow})
		if not instincts:
			# drop whatever the kids decided themselves; keep the player's own orders
			for k in kids:
				if k.team == 0 and k != sel and k.order_t <= 0.0:
					k.has_goal = false


func select_slot(s: int) -> void:
	for k in kids:
		if k.team == 0 and k.slot == s and up(k) and k != sel:
			change_sel(k)
			sfx("select")


func kid_at(p: Vector2, team: int) -> Kid:
	var best: Kid = null
	var by := -1e9
	for k in kids:
		if team >= 0 and k.team != team:
			continue
		var s := proj(k.pos)
		if absf(p.x - s.x) < 8.0 and p.y > s.y - float(CLS[k.cls]["head"]) - 2.0 and p.y < s.y + 3.0 and s.y > by:
			by = s.y
			best = k
	return best


func press_left() -> void:
	match screen:
		SC_CUT:
			if cut_t > 0.8:
				cut_t = maxf(cut_t, CUT_END - 0.45)
		SC_SLAY:
			pass
		SC_TOP:
			if top_time > 0.5:
				start_shelter()
		SC_DDP:
			ddp_click()
		SC_JAZZ:
			jz_click()
		SC_GARD:
			ga_click()
		SC_BARRY:
			if barry_t > 15.5:
				screen = SC_TITLE
				scr_t = 0.0
		SC_TITLE:
			if stats_on:
				stats_on = false
				if meph_on:
					return
			shelter = false
			screen = SC_SQUAD
			scr_t = 0.0
			sfx("select")
		SC_SQUAD:
			for n in range(2, 6):
				if size_box(n).has_point(mouse):
					team_n = n
					sfx("select")
					return
			if instinct_box().has_point(mouse):
				toggle_instincts()
				return
			if custom_open:
				if back_box().has_point(mouse):
					custom_open = false
					sfx("select")
				elif go_box().has_point(mouse):
					custom_open = false
					squad = 3
					run.clear()
					level = 0
					sfx("order")
					start_battle()
				else:
					for j in team_n:
						var sb := slot_box(j)
						if sb.has_point(mouse):
							cycle_slot(j, -1 if mouse.x < sb.position.x + 29 else 1)
				return
			if custom_btn().has_point(mouse):
				custom_open = true
				sfx("select")
				return
			var i := squad_at(mouse)
			if i >= 0:
				squad = i
				run.clear()
				level = 0
				sfx("order")
				start_battle()
		SC_INTRO:
			scr_t = maxf(scr_t, 0.9)
		SC_BATTLE:
			if paused:
				paused = false
				return
			if end_t >= 0.0:
				return
			if mouse.y >= HUD_Y:
				for s in my_n():
					if Rect2(slot_x(0, s), HUD_Y + 2, slot_w(0), 28).has_point(mouse):
						select_slot(s)
				return
			var k := kid_at(mouse, 0)
			if k != null and up(k) and k != sel:
				select_slot(k.slot)
				return
			armed = true
			hold_t = 0.0
		SC_RESULT:
			if scr_t < 0.5:
				return
			if shelter:
				if result > 0:
					shelter = false
					start_barry()
				else:
					var keep := run.duplicate()
					start_shelter()
					run = keep
					sh_intro_t = 0.0
				return
			if result > 0:
				level += 1
				if level >= LEVELS.size():
					level = 0
					start_finale()
					sfx("win")
					return
			start_battle()
		SC_FINALE:
			if scr_t > (fin_turn() + 5.0 if meph_on else 1.0):
				screen = SC_TITLE
				scr_t = 0.0


func release_left() -> void:
	var was := armed
	armed = false
	if was and screen == SC_BATTLE and not paused and end_t < 0.0 and sel != null and (sel.cls == MEPH or sel.cls == KNIGHT) and sel.st == S_IDLE and sel.cd <= 0.0:
		sel.st_t = 0.0
		sel.has_goal = false
		sel.aim = mouse_w
		sel.st = S_WINDUP
		look(sel, mouse_w - sel.pos)
		return
	if screen == SC_BATTLE and not paused and sel != null and sel.st == S_CHARGE and shot_mode == "":
		spawn_ball(sel, manual_target(sel))
		sel.st = S_THROW
		sel.st_t = 0.0


func press_right(all: bool) -> void:
	if screen != SC_BATTLE or paused or end_t >= 0.0 or sel == null or not up(sel) or mouse.y >= HUD_Y:
		return
	var target := mouse_w
	var d := kid_at(mouse, 0)
	if d != null and d.st == S_DOWN:
		target = d.pos + Vector2(-8.0 if sel.pos.x < d.pos.x else 8.0, 1.0)
	if sel.st == S_CHARGE:
		sel.st = S_IDLE
		armed = false
	if all:
		var cen := Vector2.ZERO
		var n := 0
		for k in kids:
			if k.team == 0 and up(k):
				cen += k.pos
				n += 1
		cen /= maxf(1.0, n)
		for k in kids:
			if k.team == 0 and up(k):
				set_goal(k, target + (k.pos - cen))
				k.order_t = 8.0
	else:
		set_goal(sel, target)
		sel.order_t = 8.0
	pings.append({"p": clamp_field(target), "t": 0.0, "r": 9.0, "c": c_green})
	sfx("order")


func slot_x(team: int, s: int) -> float:
	if team == 0:
		return 3.0 + s * slot_pitch()
	return W - 1.0 - team_n * 30.0 + s * 30.0


func slot_pitch() -> float:
	return 26.0 if my_n() > 5 else 30.0


func slot_w(team: int) -> float:
	return (slot_pitch() if team == 0 else 30.0) - 2.0


func squad_at(p: Vector2) -> int:
	for i in 3:
		if Rect2(8 + i * 103, 28, 98, 118).has_point(p):
			return i
	return -1


func size_box(n: int) -> Rect2:
	return Rect2(110 + (n - 2) * 16, 151, 14, 13)


func instinct_box() -> Rect2:
	return Rect2(176, 151, 136, 13)


# ------------------------------------------------------------------ drawing helpers
func txt(s: String, x: float, y: float, col: Color, sc: int = 1, align: int = 0) -> void:
	var w := (s.length() * 6 - 1) * sc
	if align == 1:
		x -= floorf(w / 2.0)
	elif align == 2:
		x -= w
	for i in s.length():
		var idx := CHARS.find(s[i])
		if idx < 0 or idx == 36:
			continue
		draw_texture_rect_region(tex_font, Rect2(x + i * 6 * sc, y, 5 * sc, 7 * sc), Rect2(idx * 6, 0, 5, 7), col)


# centred, with the thinnest outline there is: one pixel, straight sides only
func txtt(s: String, x: float, y: float, col: Color) -> void:
	for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		txt(s, x + o.x, y + o.y, c_dark, 1, 1)
	txt(s, x, y, col, 1, 1)


func txts(s: String, x: float, y: float, col: Color, sc: int = 1, align: int = 0) -> void:
	txt(s, x + sc, y + sc, c_dark, sc, align)
	txt(s, x, y, col, sc, align)


func txto(s: String, x: float, y: float, col: Color, sc: int, align: int, ocol: Color) -> void:
	for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(2, 2), Vector2(1, 2), Vector2(2, 1)]:
		txt(s, x + o.x, y + o.y, ocol, sc, align)
	txt(s, x, y, col, sc, align)


func fx(cell: int, x: float, y: float, mod: Color = Color.WHITE) -> void:
	draw_texture_rect_region(tex_fx, Rect2(roundf(x) - 8, roundf(y) - 8, 16, 16), Rect2(cell * 16, 0, 16, 16), mod)


func spr(cls: int, team: int, frame: int, x: float, y: float, face: int, mod: Color = Color.WHITE, away: bool = false) -> void:
	var row := crow(cls) * 2 + team + (20 if away and frame < 8 else 0)
	draw_set_transform(Vector2(roundf(x), roundf(y)), 0.0, Vector2(face, 1))
	draw_texture_rect_region(tex_kids, Rect2(-16, -29, 32, 32), Rect2(frame * 32, row * 32, 32, 32), mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# circle on the ground, drawn through the tilt
func ring(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		pts.append(proj(c + Vector2.from_angle(TAU * i / 20.0) * r))
	draw_polyline(pts, col, 1.0)


func box(r: Rect2, fill: Color, border: Color) -> void:
	draw_rect(r, border)
	draw_rect(r.grow(-1), fill)


func panel() -> void:
	draw_rect(Rect2(0, HUD_Y, W, H - HUD_Y), c_panel)
	draw_rect(Rect2(0, HUD_Y, W, 1), c_dark)
	draw_rect(Rect2(0, HUD_Y + 1, W, 1), Color(0.35, 0.36, 0.56))


func seg(a: Vector2, b: Vector2, col: Color) -> void:
	draw_line(a + Vector2(0.5, 0.5), b + Vector2(0.5, 0.5), col, 1.0)


func draw_wall_piece(d: Dictionary) -> void:
	var r: Rect2 = d["r"]
	var nw := rproj(r.position)
	var ne := rproj(Vector2(r.end.x, r.position.y))
	var se := rproj(r.end)
	var sw := rproj(Vector2(r.position.x, r.end.y))
	var u := Vector2(0, -float(d["h"]))
	var hu := Vector2(0, -floorf(float(d["h"]) * 0.5))
	if d["s"]:
		draw_colored_polygon(PackedVector2Array([sw, se, se + u, sw + u]), c_wall_s)
		seg(sw + hu, se + hu, c_joint)
	if d["w"]:
		draw_colored_polygon(PackedVector2Array([nw, sw, sw + u, nw + u]), c_wall_w)
		seg(nw + hu, sw + hu, c_joint)
	draw_colored_polygon(PackedVector2Array([nw + u, ne + u, se + u, sw + u]), c_wall_t)
	if d["n"]:
		seg(nw + u, ne + u, c_dark)
	if d["e"]:
		seg(ne + u, se + u, c_dark)
		if d["s"]:
			seg(se, se + u, c_dark)
	if d["s"]:
		seg(sw + u, se + u, c_joint)
		seg(sw, se, c_dark)
	if d["w"]:
		seg(nw + u, sw + u, c_joint)
		seg(nw, sw, c_dark)
		if d["n"]:
			seg(nw, nw + u, c_dark)
		if d["s"]:
			seg(sw, sw + u, c_dark)
	if d.has("st"):
		for stn: Array in d["st"]:
			var wp0: Vector2 = stn[0]
			var ws0: int = stn[1]
			var wc := Color(0.52, 0.02, 0.08) if stn[2] else Color(0.76, 0.05, 0.1)
			draw_rect(Rect2(wp0.x, wp0.y, ws0, ws0), wc)
			if int(stn[3]) > 0:
				draw_rect(Rect2(wp0.x, wp0.y + ws0, 1, int(stn[3])), wc)


# ------------------------------------------------------------------ drawing
func _draw() -> void:
	match screen:
		SC_TITLE:
			draw_title()
		SC_SQUAD:
			draw_squad()
		SC_FINALE:
			draw_finale()
		SC_CUT:
			draw_cut()
		SC_SLAY:
			draw_slay()
		SC_TOP:
			draw_top()
		SC_BARRY:
			draw_barry_scene()
		SC_DDP:
			draw_ddp()
		SC_JAZZ:
			draw_jazz()
		SC_GARD:
			draw_gard()
		_:
			draw_battle()
	if notice_t > 0.0 and screen != SC_CUT and screen != SC_SLAY:
		var nw := notice.length() * 6 + 10
		box(Rect2(160 - nw / 2, 44, nw, 15), Color(0.2, 0.02, 0.04, 0.92), c_red)
		txt(notice, 160, 48, c_yellow, 1, 1)
	if admin:
		draw_admin()
	if admin or (screen != SC_CUT and screen != SC_SLAY):
		fx(7, mouse.x, mouse.y)


func flame_row(c: Vector2, w: float, hmax: float, t: float, seed: float) -> void:
	var n := maxi(1, int(w / 5.0))
	for i in n:
		var x := roundf(c.x - w * 0.5 + i * 5.0)
		var k := absf(sin(t * 9.0 + i * 1.7 + seed)) * 0.7 + absf(sin(t * 5.3 + i * 0.6 + seed)) * 0.3
		var h := roundf(hmax * k * sin(PI * (i + 0.5) / n)) + 2.0
		draw_rect(Rect2(x, c.y - h, 6, h), Color(0.85, 0.1, 0.05))
		draw_rect(Rect2(x + 1, c.y - roundf(h * 0.7), 4, roundf(h * 0.7)), Color(1.0, 0.5, 0.1))
		draw_rect(Rect2(x + 2, c.y - roundf(h * 0.4), 2, roundf(h * 0.4)), Color(1.0, 0.9, 0.4))


func oval(c: Vector2, rx: float, ry: float, col: Color) -> void:
	if rx < 1.0 or ry < 1.0:
		return
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * i / 18.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


# The entrance: the ground splits, he climbs out of the fire and roars.
func draw_cut() -> void:
	match cut_return:
		SC_TITLE:
			draw_title()
		SC_SQUAD:
			draw_squad()
		SC_FINALE:
			draw_finale()
		_:
			draw_battle()
	var t := cut_t
	var fade := clampf(t / 0.6, 0.0, 1.0) * clampf((CUT_END - t) / 0.45, 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), Color(0.10, 0.0, 0.02, 0.86 * fade))
	draw_rect(Rect2(0, HUD_Y, W, H - HUD_Y), Color(0.06, 0.0, 0.01, 0.9 * fade))
	var roar := t >= 3.5 and t < 5.3
	var amp := 0.0
	if t > 0.5 and t < 3.5:
		amp = 1.0 + clampf((t - 0.5) / 1.5, 0.0, 1.0)
	elif roar:
		amp = 3.0
	var c := Vector2(160, 172) + Vector2(roundf(sin(t * 71.0) * amp), roundf(cos(t * 53.0) * amp))
	var open := clampf((t - 0.6) / 1.1, 0.0, 1.0) * fade
	if open > 0.0:
		for i in 4:
			oval(c, (60.0 + i * 22.0) * open, (10.0 + i * 7.0) * open, Color(1.0, 0.3, 0.05, 0.10))
		# the rift: a jagged crack with a glowing lip
		var top := PackedVector2Array()
		var bot := PackedVector2Array()
		var lip := PackedVector2Array()
		var lipb := PackedVector2Array()
		for i in 13:
			var u := i / 12.0
			var x := lerpf(-66.0, 66.0, u) * open
			var half := (10.0 * sin(PI * u) + 1.0) * open
			var jag := (3.0 if i % 2 == 0 else -2.0) * open * sin(PI * u)
			top.append(c + Vector2(x, -half + jag))
			bot.append(c + Vector2(x, half * 0.8 + jag))
			lip.append(c + Vector2(x * 1.08, -half * 1.5 + jag - 1.0))
			lipb.append(c + Vector2(x * 1.08, half * 1.3 + jag + 1.0))
		bot.reverse()
		lipb.reverse()
		draw_colored_polygon(lip + lipb, Color(1.0, 0.55, 0.1))
		draw_colored_polygon(top + bot, Color(0.16, 0.0, 0.03))
		flame_row(c + Vector2(0, -2), 120.0 * open, 34.0 * open, t, 0.0)
	var rise := clampf((t - 1.7) / 1.7, 0.0, 1.0)
	rise = rise * rise * (3.0 - 2.0 * rise)
	if rise > 0.0 and fade > 0.0:
		var fr := 7 if roar else 0
		var hpx := roundf(56.0 * rise)
		draw_set_transform(c + Vector2(0, 4), 0.0, Vector2(3, 3))
		draw_texture_rect_region(tex_meph, Rect2(-26, -hpx, 64, hpx), Rect2(fr * 64, 0, 64, hpx), Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if open > 0.0:
		flame_row(c + Vector2(0, 9), 132.0 * open, 20.0 * open, t * 1.3, 2.0)
		for i in 46:
			var ph := fmod(t * (0.35 + (i % 5) * 0.07) + i * 0.137, 1.0)
			var ex := c.x + sin(i * 12.9) * 95.0 + sin(t * 2.0 + i) * 6.0
			var ey := c.y - ph * 150.0
			draw_rect(Rect2(roundf(ex), roundf(ey), 2 if i % 3 == 0 else 1, 2 if i % 3 == 0 else 1), Color(1.0, 0.55 + 0.4 * (1.0 - ph), 0.15, (1.0 - ph) * open))
	if roar:
		for i in 3:
			var rr := fmod((t - 3.5) * 1.3 + i / 3.0, 1.0)
			draw_arc(c + Vector2(4, -104), 20.0 + rr * 150.0, 0.0, TAU, 40, Color(1.0, 0.6, 0.15, (1.0 - rr) * 0.75), 2.0)
	if t > 3.7 and fade > 0.3:
		txto("MEPHISTOPHELES", 160, 186, c_red if int(t * 12.0) % 2 == 0 else Color(1.0, 0.55, 0.15), 2, 1, c_dark)
		if t > 4.5:
			txts("JOINS YOUR SQUAD", 160, 203, c_yellow, 1, 1)
	var bar := roundf(13.0 * fade)
	draw_rect(Rect2(0, 0, W, bar), Color.BLACK)
	draw_rect(Rect2(0, H - bar, W, bar), Color.BLACK)


func draw_title() -> void:
	draw_texture(tex_bg[0], Vector2.ZERO)
	panel()
	var t := scr_t
	var dead := glitch_t > 0.0 and meph_on
	if dead:
		# what the glitch shows: the snow as it will be when he is finished
		for i in 420:
			var hx := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
			var hy := fposmod(sin(i * 78.233 + 1.7) * 24634.6345, 1.0)
			var hs := fposmod(sin(i * 3.17 + 0.4) * 9631.33, 1.0)
			var sz := 1 + int(hs * 4.0)
			var sx := roundf(hx * 320.0)
			var sy := roundf(34.0 + hy * 150.0)
			draw_rect(Rect2(sx, sy, sz, maxi(1, sz - 1)), Color(0.52, 0.02, 0.08) if i % 3 == 0 else Color(0.76, 0.05, 0.1))
			if sz >= 4:
				draw_rect(Rect2(sx + 1, sy + sz - 1, 1, 2 + int(hx * 4.0)), Color(0.76, 0.05, 0.1))
		for ri in 6:
			var px: float = [30.0, 79.0, 125.0, 172.0, 228.0, 290.0][ri]
			oval(Vector2(px, 150), 17.0, 5.0, Color(0.6, 0.02, 0.08))
			oval(Vector2(px + 3, 151), 11.0, 3.0, Color(0.8, 0.06, 0.1))
			for j in 14:
				var a := j * 0.45 + ri
				draw_rect(Rect2(roundf(px + cos(a) * (14.0 + (j % 4) * 5.0)), roundf(150.0 + sin(a) * (5.0 + (j % 3) * 3.0)), 2, 2), Color(0.76, 0.05, 0.1))
	txto("SNOWBALL", 172, 30, c_white, 4, 1, Color(0.16, 0.28, 0.66))
	var s := "CHAOS"
	for i in s.length():
		var yy := 66.0 + roundf(sin(t * 4.0 + i * 0.9) * 2.0)
		var lc := c_red if i % 2 == 0 else Color(1.0, 0.45, 0.2)
		if meph_on:
			# once he has been summoned the word burns
			flame_row(Vector2(112.0 + i * 30.0, yy + 6.0), 30.0, 26.0, t * 1.2, i * 2.1)
			flame_row(Vector2(112.0 + i * 30.0, yy + 6.0), 18.0, 15.0, t * 1.7, i * 3.3 + 1.0)
			lc = [Color(1.0, 0.9, 0.3), Color(1.0, 0.55, 0.1), c_red, Color(1.0, 0.55, 0.1)][int(t * 7.0 + i) % 4]
		txto(s[i], 100.0 + i * 30.0, yy, lc, 5, 0, c_dark)
		if meph_on:
			flame_row(Vector2(112.0 + i * 30.0, yy + 37.0), 26.0, 9.0, t * 1.5, i * 1.3 + 4.0)
	if meph_on:
		for i in 26:
			var ph := fmod(t * (0.4 + (i % 5) * 0.08) + i * 0.173, 1.0)
			draw_rect(Rect2(roundf(100.0 + fposmod(i * 37.0, 150.0) + sin(t * 2.0 + i) * 3.0), roundf(70.0 - ph * 50.0), 2 if i % 3 == 0 else 1, 2 if i % 3 == 0 else 1), Color(1.0, 0.6 + 0.3 * (1.0 - ph), 0.15, 1.0 - ph))
		var mfr := 7 if fmod(t, 3.0) > 2.4 else 0
		for i in 3:
			var fpx := 30.0 + i * 9.0
			draw_rect(Rect2(fpx, 119 + (i % 2) * 3, 4, 2), Color(0.95, 0.3, 0.05))
			draw_rect(Rect2(fpx + 1, 117 + (i % 2) * 3 - roundf(absf(sin(t * 8.0 + i)) * 3.0), 2, 3), Color(1.0, 0.8, 0.3))
		if glitch_t <= 0.0:
			# during a glitch he is not standing here: he is the one filling the screen
			fx(3, 54, 119)
			fx(3, 62, 119)
			draw_set_transform(Vector2(58, 120), 0.0, Vector2.ONE)
			draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(mfr * 64, 0, 64, 56))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			sword_fire(Vector2(58, 120), mfr, 1.0, 1.0)
	if fmod(t, 0.9) < 0.6:
		txts("CLICK TO START", 172, 108, c_yellow, 1, 1)
	# class roster
	for ri in 6:
		var i: int = PICKS[ri]
		var x: float = [30.0, 79.0, 125.0, 172.0, 228.0, 290.0][ri]
		var ph := fmod(t * 0.9 + ri * 0.45, 2.4)
		var fr := 0
		if ph < 0.45:
			fr = 3
		elif ph < 0.65:
			fr = 4
		if dead:
			# flat on their backs
			draw_set_transform(Vector2(x + 14.0, 149.0), -PI / 2.0, Vector2(1, 1))
			draw_texture_rect_region(tex_kids, Rect2(-16, -29, 32, 32), Rect2(5 * 32, crow(i) * 2 * 32, 32, 32))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for j in 5:
				draw_rect(Rect2(x - 8.0 + j * 4.0, 143.0 + (j % 2) * 3.0, 2, 2), Color(0.76, 0.05, 0.1))
		else:
			fx(3, x, 150)
			spr(i, 0, fr, x, 151, 1)
		txtt(CLS[i]["name"], x, 157, c_yellow)
		txtt(CLS[i]["tag"], x, 168, c_white)
	icon_mouse(5, 195, 0)
	txt("LEFT CLICK: PICK A RASCAL - HOLD, RELEASE TO THROW", 18, 198, c_white)
	icon_mouse(5, 208, 1)
	txt("RIGHT CLICK OR WASD: MOVE", 18, 211, Color(0.7, 0.76, 0.95))
	icon_key(176, 210, 24)
	txt("SPACE: INSTINCTS", 204, 211, Color(0.7, 0.76, 0.95))
	if meph_on:
		txts("TAB: KILL STATS", 316, 4, c_yellow, 1, 2)
	if stats_on and meph_on:
		draw_stats()
	if glitch_t > 0.0 and meph_on:
		var gf := int(t * 30.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.3, 0.0, 0.02, 0.6))
		draw_set_transform(Vector2(160.0 + roundf(sin(gf * 1.7) * 6.0), 196), 0.0, Vector2(3, 3))
		draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(7 * 64, 0, 64, 56), Color(1.0, 0.45, 0.45, 0.8))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for i in 11:
			var gy := fposmod(sin(gf * 12.9898 + i * 78.233) * 43758.5453, 1.0) * H
			var gh := 2.0 + fposmod(sin(gf * 3.7 + i * 11.1) * 9731.3, 1.0) * 11.0
			var gx := (fposmod(sin(gf * 7.1 + i * 5.3) * 5171.7, 1.0) - 0.5) * 80.0
			draw_rect(Rect2(roundf(gx), roundf(gy), W, roundf(gh)), Color(0.95, 0.05, 0.1, 0.55) if i % 3 == 0 else Color(0, 0, 0, 0.75))
		txto("CHAOS", 160.0 + roundf(sin(gf * 2.3) * 9.0), 26, Color(0.2, 0.9, 0.9), 6, 1, Color.BLACK)
		txto("CHAOS", 160.0 + roundf(sin(gf * 2.3 + 1.0) * 9.0), 28, c_red, 6, 1, Color.BLACK)
		if gf % 3 != 0:
			txts("NONE SHALL LIVE", 160, 210, c_yellow, 1, 1)


# a little mouse with one button lit (0 left, 1 right)
func icon_mouse(x: float, y: float, button: int) -> void:
	draw_rect(Rect2(x + 1, y, 7, 12), c_dark)
	draw_rect(Rect2(x, y + 1, 9, 10), c_dark)
	draw_rect(Rect2(x + 1, y + 1, 7, 10), Color(0.9, 0.92, 1.0))
	draw_rect(Rect2(x + 1, y + 9, 7, 2), Color(0.66, 0.72, 0.9))
	draw_rect(Rect2(x + 1 + button * 4, y + 1, 3, 4), c_yellow if fmod(scr_t, 1.0) < 0.7 else c_red)
	draw_rect(Rect2(x + 4, y + 1, 1, 4), c_dark)
	draw_rect(Rect2(x + 1, y + 5, 7, 1), c_dark)
	draw_rect(Rect2(x + 4, y - 2, 1, 2), c_dark)


# a wide key cap (the space bar)
func icon_key(x: float, y: float, w: float) -> void:
	draw_rect(Rect2(x, y, w, 9), c_dark)
	draw_rect(Rect2(x + 1, y + 1, w - 2, 6), Color(0.9, 0.92, 1.0))
	draw_rect(Rect2(x + 1, y + 6, w - 2, 2), Color(0.66, 0.72, 0.9))
	draw_rect(Rect2(x + 6, y + 4, w - 12, 1), c_dark)
	draw_rect(Rect2(x + 6, y + 3, 1, 1), c_dark)
	draw_rect(Rect2(x + w - 7, y + 3, 1, 1), c_dark)


func custom_btn() -> Rect2:
	return Rect2(222, 6, 92, 15)


func slot_box(j: int) -> Rect2:
	return Rect2(160.0 - (team_n * 60 - 2) / 2.0 + j * 60, 30, 58, 100)


func back_box() -> Rect2:
	return Rect2(62, 170, 84, 16)


func go_box() -> Rect2:
	return Rect2(174, 170, 84, 16)


func cycle_slot(j: int, step: int) -> void:
	var at := PICKS.find(custom[j])
	custom[j] = PICKS[posmod(at + step, PICKS.size())]
	sfx("select")


func draw_custom() -> void:
	txto("BUILD YOUR SQUAD", 160, 7, c_yellow, 2, 1, c_dark)
	var hovc := -1
	for j in team_n:
		var r := slot_box(j)
		var hot := r.has_point(mouse)
		if hot:
			hovc = j
		var cl: int = custom[j]
		box(r, Color(0.24, 0.27, 0.52) if hot else Color(0.16, 0.18, 0.36), c_yellow if hot else c_dark)
		txt(str(j + 1), r.position.x + 4, r.position.y + 4, c_grey)
		draw_rect(Rect2(r.position.x + 4, r.position.y + 14, 50, 38), Color(0.86, 0.91, 0.99))
		var fr: int = [1, 0, 2, 0][int(scr_t * 8.0 + j) % 4] if hot else 0
		spr(cl, 0, fr, r.position.x + 29, r.position.y + 47, 1)
		txt(CLS[cl]["name"], r.position.x + 29, r.position.y + 56, c_yellow, 1, 1)
		txt(CLS[cl]["tag"], r.position.x + 29, r.position.y + 66, c_white, 1, 1)
		var hp: int = CLS[cl]["hp"]
		for i in hp:
			draw_rect(Rect2(r.position.x + 29 - hp * 2 + i * 4, r.position.y + 77, 3, 3), c_green)
		# the two arrows: left half of the card goes back, right half goes on
		var lh := hot and mouse.x < r.position.x + 29
		var rh := hot and not lh
		var ay := r.position.y + 91.0
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 8, ay), Vector2(r.position.x + 15, ay - 5), Vector2(r.position.x + 15, ay + 5)]), c_yellow if lh else c_grey)
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 50, ay), Vector2(r.position.x + 43, ay - 5), Vector2(r.position.x + 43, ay + 5)]), c_yellow if rh else c_grey)
	if hovc >= 0:
		txts(CLS[custom[hovc]]["desc"], 160, 137, c_white, 1, 1)
	else:
		txts("CLICK A RASCAL TO SWAP THEM FOR ANOTHER", 160, 137, c_white, 1, 1)
	var bb := back_box()
	box(bb, Color(0.3, 0.16, 0.2), c_yellow if bb.has_point(mouse) else c_dark)
	txt("BACK", bb.position.x + 42, bb.position.y + 5, c_white, 1, 1)
	var gb := go_box()
	box(gb, Color(0.12, 0.36, 0.2), c_yellow if gb.has_point(mouse) else c_dark)
	txt("START FIGHT", gb.position.x + 42, gb.position.y + 5, c_yellow, 1, 1)
	if meph_on:
		txt("MEPHISTOPHELES COMES TOO", 160, 198, c_red, 1, 1)
	else:
		txt("EACH RASCAL CAN BE THAWED OUT ONCE BY A TEAMMATE", 160, 198, Color(0.75, 0.82, 1.0), 1, 1)
	txt("YOU CAN TAKE THE SAME RASCAL MORE THAN ONCE", 160, 210, Color(0.7, 0.76, 0.95), 1, 1)


func draw_squad_common() -> void:
	txts("RASCALS PER SIDE", 10, 154, c_white)
	for n in range(2, 6):
		var b := size_box(n)
		var on := n == team_n
		box(b, Color(0.5, 0.4, 0.1) if on else Color(0.16, 0.18, 0.36), c_yellow if on or b.has_point(mouse) else c_dark)
		txt(str(n), b.position.x + 4, b.position.y + 3, c_yellow if on else c_white)
	var ib := instinct_box()
	box(ib, Color(0.12, 0.36, 0.2) if instincts else Color(0.3, 0.16, 0.2), c_yellow if ib.has_point(mouse) else c_dark)
	# the space bar on the button itself says how to flip it
	icon_key(ib.position.x + 4, ib.position.y + 2, 24)
	txt("INSTINCTS: ON" if instincts else "INSTINCTS: OFF", ib.position.x + 82, ib.position.y + 3, c_green if instincts else c_grey, 1, 1)


func draw_squad() -> void:
	draw_texture(tex_bg[1], Vector2.ZERO)
	draw_rect(Rect2(0, 0, W, HUD_Y), Color(0.08, 0.10, 0.25, 0.5))
	panel()
	if custom_open:
		draw_custom()
		draw_squad_common()
		return
	txto("PICK YOUR SQUAD", 112, 7, c_yellow, 2, 1, c_dark)
	var cb := custom_btn()
	box(cb, Color(0.12, 0.36, 0.2) if cb.has_point(mouse) else Color(0.16, 0.18, 0.36), c_yellow)
	txt("BUILD YOUR OWN", cb.position.x + 46, cb.position.y + 4, c_yellow if cb.has_point(mouse) else c_white, 1, 1)
	var hov := squad_at(mouse)
	for i in 3:
		var q: Dictionary = SQUADS[i]
		var r := Rect2(8 + i * 103, 28, 98, 118)
		box(r, Color(0.16, 0.18, 0.36) if i != hov else Color(0.24, 0.27, 0.52), c_yellow if i == hov else c_dark)
		txts(q["name"], r.position.x + 49, r.position.y + 5, c_yellow if i == hov else c_white, 1, 1)
		draw_rect(Rect2(r.position.x + 4, r.position.y + 18, 90, 36), Color(0.86, 0.91, 0.99))
		var ks: Array = q["kids"]
		var x0 := r.position.x + 49 - (team_n - 1) * 8.5 - (8.0 if meph_on else 0.0)
		if meph_on:
			draw_texture_rect_region(tex_meph, Rect2(r.position.x + 52, r.position.y, 64, 56), Rect2(0, 0, 64, 56))
			sword_fire(Vector2(r.position.x + 78, r.position.y + 52), 0, 1.0, 1.0)
			txt("MEPHISTOPHELES", r.position.x + 49, r.position.y + 57 + team_n * 10, c_red, 1, 1)
		for j in team_n:
			var fr := 0
			if i == hov:
				fr = [1, 0, 2, 0][int(scr_t * 8.0 + j) % 4]
			spr(ks[j], 0, fr, x0 + j * 17, r.position.y + 49, 1)
		for j in team_n:
			txt(CLS[ks[j]]["name"], r.position.x + 49, r.position.y + 57 + j * 10, Color(0.8, 0.86, 1.0), 1, 1)
	draw_squad_common()
	var ib := instinct_box()
	if cb.has_point(mouse):
		txts("PICK EVERY RASCAL IN YOUR SQUAD YOURSELF", 160, 169, c_white, 1, 1)
	elif ib.has_point(mouse) or hov < 0:
		txts("ON: TEAMMATES TAKE COVER AND FIGHT ON THEIR OWN" if instincts else "OFF: NOBODY MOVES OR THROWS UNLESS YOU DO IT", 160, 169, c_white, 1, 1)
	else:
		txts(SQUADS[hov]["desc"], 160, 169, c_white, 1, 1)
		txts("EACH RASCAL CAN BE THAWED OUT ONCE BY A TEAMMATE", 160, 180, Color(0.75, 0.82, 1.0), 1, 1)
	txt("PITCHER: STRAIGHT   LOBBER: SPLASH   RUSHER: FAST", 160, 198, c_white, 1, 1)
	txt("BRUISER: TOUGH   COCOA KID: REVIVES   SQUIRE: SWORD", 160, 210, Color(0.7, 0.76, 0.95), 1, 1)


func draw_hell(a: float, t: float) -> void:
	# sky
	for i in 16:
		var u := i / 15.0
		draw_rect(Rect2(0, i * 11, W, 11), Color(lerpf(0.16, 0.85, u * u), lerpf(0.0, 0.28, u * u), lerpf(0.05, 0.04, u), a))
	# a huge dim sun
	for i in 4:
		oval(Vector2(160, 150), 70.0 - i * 12.0, 56.0 - i * 10.0, Color(1.0, 0.5 + i * 0.1, 0.1, 0.16 * a))
	# two ranges of jagged peaks
	for layer in 2:
		var pts := PackedVector2Array()
		pts.append(Vector2(0, 180))
		for i in 33:
			var x := i * 10.0
			var h := absf(sin(i * (1.9 + layer * 0.8) + layer * 2.0)) * (46.0 - layer * 16.0) + absf(sin(i * 0.37 + layer)) * 30.0
			h *= 0.45 + 0.55 * absf(x - 160.0) / 160.0
			pts.append(Vector2(x, 150.0 + layer * 14.0 - h))
		pts.append(Vector2(W, 180))
		draw_colored_polygon(pts, Color(0.2 - layer * 0.1, 0.02, 0.06 - layer * 0.02, a))
	# rivers of lava running down them
	for i in 5:
		var lx := 22.0 + i * 68.0 + (20.0 if i == 2 else 0.0) * (1.0 if i % 2 == 0 else -1.0)
		if i == 2:
			continue
		for j in 9:
			draw_rect(Rect2(roundf(lx + sin(j * 1.3 + i) * 5.0), 128 + j * 6, 3, 6), Color(1.0, 0.45 + 0.3 * absf(sin(t * 3.0 + j + i)), 0.08, a))


func draw_throne(ty: float) -> void:
	var stone := Color(0.17, 0.11, 0.16)
	var stone2 := Color(0.27, 0.17, 0.22)
	var blood := Color(0.42, 0.05, 0.09)
	# back, with spikes
	for i in 5:
		var sx := 126.0 + i * 17.0
		var sh := 34.0 if i == 2 else (22.0 if i % 2 == 1 else 28.0)
		draw_colored_polygon(PackedVector2Array([Vector2(sx - 7, 46 + ty), Vector2(sx, 46 - sh + ty), Vector2(sx + 7, 46 + ty)]), stone)
		draw_line(Vector2(sx - 1, 44 + ty), Vector2(sx, 48 - sh + ty), stone2, 1.0)
	draw_rect(Rect2(122, 44 + ty, 76, 140), stone)
	draw_rect(Rect2(122, 44 + ty, 3, 140), stone2)
	draw_rect(Rect2(130, 52 + ty, 60, 80), blood)
	draw_rect(Rect2(130, 52 + ty, 60, 2), Color(0.6, 0.1, 0.12))
	draw_texture_rect_region(tex_fx, Rect2(152, 34 + ty, 16, 16), Rect2(160, 0, 16, 16))
	# arms
	for si in 2:
		var sd := -1.0 if si == 0 else 1.0
		var ax := 160.0 + sd * 46.0
		draw_rect(Rect2(ax - 9, 106 + ty, 18, 80), stone)
		draw_rect(Rect2(ax - 9, 106 + ty, 18, 3), stone2)
		draw_texture_rect_region(tex_fx, Rect2(ax - 8, 110 + ty, 16, 16), Rect2(160, 0, 16, 16))
		flame_row(Vector2(ax, 106 + ty), 16.0, 14.0, scr_t * 1.4, sd * 2.0)


func draw_throne_front(ty: float) -> void:
	var stone := Color(0.17, 0.11, 0.16)
	var stone2 := Color(0.27, 0.17, 0.22)
	draw_rect(Rect2(124, 126 + ty, 72, 60), Color(0.22, 0.13, 0.19))
	draw_rect(Rect2(124, 126 + ty, 72, 3), stone2)
	draw_rect(Rect2(104, 158 + ty, 112, 30), stone)
	draw_rect(Rect2(104, 158 + ty, 112, 2), stone2)
	draw_rect(Rect2(92, 168 + ty, 136, 20), Color(0.13, 0.08, 0.12))
	draw_rect(Rect2(92, 168 + ty, 136, 2), stone2)
	for i in 3:
		draw_texture_rect_region(tex_fx, Rect2(128 + i * 24, 140 + ty, 16, 16), Rect2(160, 0, 16, 16))


func draw_finale() -> void:
	draw_texture(tex_bg[3], Vector2.ZERO)
	for stn: Array in stains:
		var sp0: Vector2 = stn[0]
		var ss0: int = stn[1]
		draw_rect(Rect2(sp0.x, sp0.y, ss0, maxi(1, ss0 - 1)), stain_col(stn))
	panel()
	var t := scr_t
	var twist := meph_on
	var turn := fin_turn()
	var dark := clampf((t - turn + 0.5) / 0.9, 0.0, 1.0) if twist else 0.0
	var hell := clampf((t - turn - 0.2) / 1.0, 0.0, 1.0) if twist else 0.0
	var thr := clampf((t - turn - 1.3) / 1.5, 0.0, 1.0) if twist else 0.0
	thr = thr * thr * (3.0 - 2.0 * thr)
	var ty := (1.0 - thr) * 150.0
	var ks: Array = squad_kids()
	# the squad
	for j in team_n:
		var x := fin_x(j)
		var fr := 7 if int(t * 5.0 + j) % 2 == 0 else 0
		if twist and fin_kills > team_n - 1 - j:
			fr = 9
		elif twist and t >= 2.75:
			fr = 5
		if fr != 9:
			fx(3, x, 160)
		spr(ks[j], 0, fr, x, 161, 1)
	for q in parts:
		draw_rect(Rect2(roundf(q.p.x), roundf(q.p.y - q.z), q.s, q.s), q.col)
	if dark > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0.10, 0.0, 0.02, 0.8 * dark))
	if hell > 0.0:
		# the neighborhood is gone
		draw_hell(hell, t)
		if thr > 0.0:
			draw_throne(ty)
		# his court crawls up to watch
		var tints := [Color(0.6, 0.3, 0.85), Color(1.0, 0.6, 0.25), Color(0.55, 0.6, 0.65), Color(0.9, 0.3, 0.5), Color(0.5, 0.75, 0.4), Color(0.75, 0.45, 0.2)]
		var dxs := [26.0, 54.0, 82.0, 238.0, 266.0, 294.0]
		for i in 6:
			var d := clampf((t - turn - 0.7 - i * 0.14) / 0.5, 0.0, 1.0)
			if d <= 0.0:
				continue
			var dy := 178.0 + (i % 2) * 8.0 + (1.0 - d) * 60.0
			var dfr := 7 if int(t * 4.0 + i) % 2 == 0 else 0
			var dsc := 0.75 if i % 3 == 1 else 1.0
			draw_set_transform(Vector2(dxs[i], roundf(dy)), 0.0, Vector2((1.0 if i < 3 else -1.0) * dsc, dsc))
			draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(dfr * 64, 112, 64, 56), tints[i])
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# him
	var mx := 160.0
	var my := 161.0
	if twist and t >= 2.5:
		mx = fin_x(team_n - 1) + 30.0
		var fr := 3
		var face := -1
		var sc := 1.0
		if t < 3.1:
			var u := (t - 2.5) / 0.6
			my = lerpf(-30.0, 161.0, u * u)
			fr = 7
		elif t < fin_kill_t(0):
			fr = 3
		elif t < fin_done():
			var idx := clampi(int((t - fin_kill_t(0)) / 0.22), 0, team_n - 1)
			mx = fin_x(team_n - 1 - idx) + 15.0
			fr = 4 if t - fin_kill_t(idx) < 0.13 else 3
		else:
			var u2 := clampf((t - fin_done()) / 0.45, 0.0, 1.0)
			mx = lerpf(fin_x(0) + 15.0, 160.0, u2)
			my = minf(lerpf(161.0, 172.0, u2), 150.0 + ty)
			face = 1
			fr = [1, 0, 2, 0][int(t * 9.0) % 4] if u2 < 1.0 else (7 if int(t * 5.0) % 2 == 0 else 0)
			if thr >= 1.0:
				fr = 0 if t < turn + 3.3 else (7 if int(t * 3.0) % 2 == 0 else 0)
			sc = 1.0 + dark
		if my > 150.0 and thr <= 0.0:
			fx(3, mx - 4, my - 1)
			fx(3, mx + 4, my - 1)
		draw_set_transform(Vector2(roundf(mx), roundf(my)), 0.0, Vector2(face * sc, sc))
		draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(fr * 64, 0, 64, 56))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		sword_fire(Vector2(roundf(mx), roundf(my)), fr, float(face), sc)
	if hell > 0.0:
		if thr > 0.0:
			draw_throne_front(ty)
		# scorched ground in front of everything
		draw_rect(Rect2(0, 186, W, 38), Color(0.09, 0.02, 0.04, hell))
		draw_rect(Rect2(0, 186, W, 2), Color(0.9, 0.3, 0.05, hell))
	if dark > 0.0:
		flame_row(Vector2(160, 200), 320.0, 22.0 * dark, t, 0.0)
		flame_row(Vector2(160, 204), 320.0, 12.0 * dark, t * 1.3, 2.0)
		for i in 40:
			var ph := fmod(t * (0.35 + (i % 5) * 0.07) + i * 0.137, 1.0)
			draw_rect(Rect2(roundf(160.0 + sin(i * 12.9) * 150.0), roundf(190.0 - ph * 170.0), 2 if i % 3 == 0 else 1, 2 if i % 3 == 0 else 1), Color(1.0, 0.55 + 0.4 * (1.0 - ph), 0.15, (1.0 - ph) * dark))
	# the crown burns into being on his head
	var ct := t - (turn + 3.3)
	if twist and ct > 0.0:
		var cc := Vector2(roundf(mx) + 1.0, roundf(my) - 86.0)
		var burst := 1.0 - clampf(ct / 0.6, 0.0, 1.0)
		if burst > 0.0:
			flame_row(cc + Vector2(0, 8), 44.0, 46.0 * burst, t * 2.0, 7.0)
			for i in 12:
				var d2 := Vector2.from_angle(i * TAU / 12.0)
				draw_line(cc + d2 * (8.0 + (1.0 - burst) * 20.0), cc + d2 * (16.0 + (1.0 - burst) * 34.0), Color(1.0, 0.8, 0.3, burst), 2.0)
		var ca := clampf(ct / 0.35, 0.0, 1.0)
		flame_row(cc + Vector2(0, -6), 26.0, 12.0, t * 1.8, 5.0)
		var gold := Color(1.0, 0.84, 0.2, ca)
		var gold2 := Color(0.8, 0.5, 0.08, ca)
		draw_rect(Rect2(cc.x - 13, cc.y, 26, 7), gold2)
		draw_rect(Rect2(cc.x - 12, cc.y + 1, 24, 4), gold)
		for i in 4:
			var px := cc.x - 12.0 + i * 8.0
			draw_colored_polygon(PackedVector2Array([Vector2(px - 3, cc.y + 1), Vector2(px, cc.y - 9), Vector2(px + 3, cc.y + 1)]), gold)
			draw_rect(Rect2(px - 1, cc.y - 11, 2, 2), Color(1.0, 0.3, 0.2, ca))
		for i in 3:
			draw_rect(Rect2(cc.x - 9 + i * 8, cc.y + 2, 2, 2), Color(0.9, 0.1, 0.15, ca))
	# titles: the old one flickers out, the new one burns in
	var old_a := 1.0
	if twist and t > turn - 0.5:
		old_a = 0.0 if t > turn or int(t * 24.0) % 2 == 0 else 1.0
	if old_a > 0.0:
		txto("NEIGHBORHOOD", 160, 60, c_white, 3, 1, Color(0.16, 0.28, 0.66))
		txto("CHAMPS!", 160, 90, c_yellow, 4, 1, c_dark)
	if twist and t > turn:
		var pop := clampf((t - turn) / 0.25, 0.0, 1.0)
		var fc := c_red if int(t * 10.0) % 2 == 0 else Color(1.0, 0.55, 0.15)
		var big_t := thr < 0.3
		txto("MEPH IS THE ONLY WINNER" if not big_t else "MEPH IS THE", 160, (16 if not big_t else 30) - roundf((1.0 - pop) * 20.0), fc, 2 if not big_t else 3, 1, c_dark)
		if big_t and t > turn + 0.5:
			txto("ONLY WINNER", 160, 58, c_yellow, 3, 1, c_dark)
	var bar := roundf(12.0 * dark)
	draw_rect(Rect2(0, 0, W, bar), Color.BLACK)
	draw_rect(Rect2(0, H - bar, W, bar), Color.BLACK)
	if twist:
		if t > turn + 5.0 and fmod(t, 0.9) < 0.6:
			txts("CLICK TO PLAY AGAIN", 160, 202, c_white, 1, 1)
		elif t < turn - 0.5:
			txt("YOU WON EVERY SNOWBALL FIGHT ON THE BLOCK", 160, 204, c_white, 1, 1)
	else:
		if fmod(t, 0.9) < 0.6:
			txts("CLICK TO PLAY AGAIN", 160, 174, c_white, 1, 1)
		txt("YOU WON EVERY SNOWBALL FIGHT ON THE BLOCK", 160, 204, c_white, 1, 1)


func kid_frame(k: Kid) -> int:
	match k.st:
		S_CHARGE, S_WINDUP:
			return 3
		S_THROW:
			return 4
		S_HIT, S_BURN:
			return 5
		S_SPRAY:
			return 3
		S_REVIVE:
			return 6
		S_DOWN:
			return 8
		S_OUT:
			return 9
		S_CHEER:
			return 7 if int(k.anim * 5.0 + k.slot) % 2 == 0 else 0
	if k.moving:
		return [1, 0, 2, 0][int(k.anim * 9.0) % 4]
	return 0


func draw_battle() -> void:
	var lv: Dictionary = SHELTER if shelter else LEVELS[level]
	if shelter:
		draw_shelter_bg()
	else:
		draw_texture(tex_bg[lv["bg"]], Vector2.ZERO)
	var live := screen == SC_BATTLE and end_t < 0.0
	for stn: Array in stains:
		var sp0: Vector2 = stn[0]
		var ss0: int = stn[1]
		var sc0 := stain_col(stn)
		draw_rect(Rect2(sp0.x, sp0.y, ss0, maxi(1, ss0 - 1)), sc0)
	draw_snakes()
	for fr0: Dictionary in fires:
		var fs := rproj(fr0["p"])
		var ft: float = fr0["t"]
		draw_rect(Rect2(fs.x - 3, fs.y - 1, 6, 2), Color(0.18, 0.08, 0.06, 0.75 * (1.0 - ft / 6.0)))
		draw_rect(Rect2(fs.x - 2, fs.y - 2, 4, 4), Color(0.18, 0.08, 0.06, 0.5 * (1.0 - ft / 6.0)))
		if ft < 2.6:
			for i in 3:
				var fh := roundf((2.0 + 5.0 * absf(sin(battle_t * 14.0 + i * 2.1 + fs.x))) * (1.0 - ft / 2.6)) + 1.0
				draw_rect(Rect2(fs.x - 3 + i * 2, fs.y - fh, 2, fh), Color(0.95, 0.25, 0.05))
				draw_rect(Rect2(fs.x - 3 + i * 2, fs.y - roundf(fh * 0.5), 1, roundf(fh * 0.5)), Color(1.0, 0.85, 0.3))
	for pg: Dictionary in pings:
		var f: float = pg["t"] / 0.5
		var col: Color = pg["c"]
		col.a = 1.0 - f
		var rr: float = pg["r"]
		ring(pg["p"], rr * (0.5 + f * 0.6), col)
	if live and sel != null and up(sel):
		ring(sel.pos, 8.0, c_yellow)
		if sel.cls == MEPH:
			ring(sel.pos, 26.0 * reach(sel), Color(1.0, 0.3, 0.2, 0.55))
		elif sel.cls == KNIGHT:
			ring(sel.pos, 21.0, Color(0.6, 0.85, 1.0, 0.6))
		if sel.has_goal:
			ring(sel.goal, 4.0, c_green)
		if sel.st == S_CHARGE:
			var tg := manual_target(sel)
			var n := int(sel.pos.distance_to(tg) / 7.0)
			for i in range(1, n):
				var p := rproj(sel.pos.lerp(tg, float(i) / n))
				draw_rect(Rect2(p.x, p.y, 1, 1), c_dark)
				draw_rect(Rect2(p.x - 1, p.y - 1, 1, 1), c_yellow)
			var sp: float = CLS[sel.cls]["splash"]
			if sp > 0.0:
				ring(tg, sp, c_yellow)
			ring(tg, 5.0, c_dark)
			ring(tg, 4.0, c_yellow)
			var ts := rproj(tg)
			draw_rect(Rect2(ts.x - 1, ts.y - 1, 2, 2), c_red)
	# depth-sorted world: whatever is lower on screen is nearer the camera
	var items: Array = []
	for o in obstacles:
		if o.tex != null:
			items.append([proj(o.pos).y, 0, o])
		elif shelter:
			# only the shelter has tables; snow walls draw themselves piece by piece
			items.append([proj(o.pos).y, 9, o])
	for wp: Dictionary in wall_pieces:
		items.append([wp["key"], 3, wp])
	for k in kids:
		items.append([proj(k.pos).y - (2.0 if not up(k) else 0.0), 1, k])
	for b in balls:
		items.append([proj(b.p).y + 2.0, 2, b])
	if pet != null:
		items.append([proj(pet.pos).y - (2.0 if pet.st == 3 else 0.0), 8, pet])
	# hellfire is sorted in with everything else so it never draws over a barrier in front of it
	for f: Dictionary in hfires:
		items.append([f.get("key", proj(f["p"]).y + 0.5), 5, f])
	for k in kids:
		if k.cls == MEPH and k.st == S_SPRAY:
			var ha := proj(k.pos) + Vector2(k.face * 7.0, -30.0)
			var tipw := spray_tip(k)
			var tip_on := wall_at(tipw)
			var hb := proj(tipw) - Vector2(0, float(tip_on.get("h", 0.0)))
			var hgrow := clampf(k.st_t / 0.18, 0.0, 1.0)
			var hperp := (hb - ha).orthogonal().normalized()
			var gy0 := proj(k.pos).y
			for i in 70:
				var fr2 := fmod(battle_t * 3.2 + i * 0.1618, 1.0) * hgrow
				var sp2 := ha.lerp(hb, fr2) + hperp * sin(i * 12.9 + battle_t * 11.0) * (1.0 + 8.0 * fr2)
				sp2.y -= sin(fr2 * PI) * 5.0
				var sz := 2.0 + floorf(fr2 * 3.0)
				var fc := Color(1.0, 0.95, 0.6) if fr2 < 0.3 else (Color(1.0, 0.55, 0.1) if fr2 < 0.7 else Color(0.9, 0.14, 0.05))
				var gw := k.pos.lerp(tipw, fr2)
				var over := wall_at(gw)
				var skey := proj(gw).y + 1.5 if over.is_empty() else float(over["key"]) + 0.7
				items.append([skey, 6, [Rect2(roundf(sp2.x - sz / 2.0), roundf(sp2.y - sz / 2.0), sz, sz), fc]])
			items.append([proj(tipw).y + 2.0 if tip_on.is_empty() else float(tip_on["key"]) + 0.8, 7, [hb, hgrow]])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for it: Array in items:
		if it[1] == 0:
			var o: Obstacle = it[2]
			var os := rproj(o.pos)
			draw_texture(o.tex, Vector2(os.x - floorf(o.tex.get_width() / 2.0), os.y - o.tex.get_height() + 1))
		elif it[1] == 3:
			draw_wall_piece(it[2])
		elif it[1] == 9:
			var to9: Obstacle = it[2]
			draw_table(rproj(to9.pos))
		elif it[1] == 1:
			var k: Kid = it[2]
			var ks := proj(k.pos)
			if k.st != S_OUT:
				fx(3, ks.x, ks.y - 1)
			var mod := Color.WHITE
			if k.flash > 0.0 and int(k.flash * 30.0) % 2 == 0:
				mod = Color(1.0, 0.55, 0.55)
			if k.cls == MEPH:
				var mf := kid_frame(k)
				if k.st != S_OUT:
					fx(3, ks.x - 4, ks.y - 1)
					fx(3, ks.x + 4, ks.y - 1)
				if k.rage and up(k):
					flame_row(ks.round() + Vector2(0, 1), 30.0, 12.0, battle_t, 0.0)
				draw_set_transform(ks.round(), 0.0, Vector2(k.face, 1))
				var sheathed := shelter and sh_intro_t > 1.2
				draw_texture_rect_region(tex_meph, Rect2(-26, -52, 64, 56), Rect2(mf * 64, 112 if sheathed else (56 if k.away and mf < 8 else 0), 64, 56), mod)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				if not sheathed:
					sword_fire(ks.round(), mf, float(k.face), 1.0)
				draw_gore(k, ks.round())
			elif k.st == S_BURN:
				var bt := k.st_t
				var flip := 1.0 if int(bt * 5.0) % 2 == 0 else -1.0
				var g := 1.0 - 0.8 * clampf(bt / 1.8, 0.0, 1.0)
				draw_set_transform(ks.round() + Vector2(roundf(sin(bt * 31.0) * 3.0), -5), flip * PI / 2.0 + sin(bt * 23.0) * 0.5, Vector2.ONE)
				draw_texture_rect_region(tex_kids, Rect2(-16, -18, 32, 32), Rect2(5 * 32, (crow(k.cls) * 2 + tm(k)) * 32, 32, 32), Color(maxf(g, 0.3), g, g * 0.8))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				flame_row(ks.round() + Vector2(0, 2), 28.0, 22.0, battle_t * 1.5, float(k.slot))
			elif k.st == S_OUT and k.gone:
				pass
			elif k.st == S_OUT and k.ash:
				# a little heap of ash
				for ai_ in 26:
					var ax := sin(ai_ * 7.7) * 8.0
					var ah := (1.0 - absf(ax) / 9.0) * 5.0
					draw_rect(Rect2(roundf(ks.x + ax), roundf(ks.y - ah * fposmod(ai_ * 0.37, 1.0)), 2, 2), Color(0.3, 0.3, 0.33) if ai_ % 3 != 0 else Color(0.5, 0.5, 0.54))
				draw_rect(Rect2(ks.x - 9, ks.y, 18, 1), Color(0.16, 0.16, 0.2))
			else:
				spr(k.cls, tm(k), kid_frame(k), ks.x, ks.y, k.face, mod, k.away)
				if is_person(k) and sh_hostile and up(k):
					# whatever came to hand in the kitchen
					var wx9 := roundf(ks.x) + k.face * (9 if k.st == S_THROW else 6)
					var wy9 := roundf(ks.y) - (15 if k.st == S_WINDUP else 11)
					if k.slot % 3 == 0:
						draw_rect(Rect2(wx9 - 2, wy9 - 3, 5, 4), c_dark)
						draw_rect(Rect2(wx9 - 1, wy9 - 2, 3, 2), Color(0.45, 0.46, 0.52))
						draw_rect(Rect2(wx9, wy9 + 1, 1, 3), Color(0.3, 0.2, 0.14))
					else:
						draw_rect(Rect2(wx9, wy9 - 5, 1, 5), Color(0.85, 0.88, 0.95))
						draw_rect(Rect2(wx9, wy9, 1, 2), Color(0.3, 0.2, 0.14))
				draw_gore(k, ks.round())
		elif it[1] == 8:
			var pq: Pet = it[2]
			var pet_s := rproj(pq.pos)
			var pet_f := 0
			var pet_hop := 0.0
			if pq.st == 0 and pq.goal.distance_to(pq.pos) >= 3.0:
				pet_f = 1 if int(pq.anim * 10.0) % 2 == 0 else 2
				pet_hop = roundf(absf(sin(pq.anim * 10.0)) * 3.0)
			elif pq.st == 1:
				pet_f = 3
			elif pq.st == 2:
				pet_f = 4 if int(pq.st_t * 16.0) % 2 == 0 else 5
			elif pq.st == 3:
				pet_f = 6
			if pq.st != 3:
				fx(4, pet_s.x, pet_s.y)
			draw_set_transform(Vector2(pet_s.x, pet_s.y - pet_hop), 0.0, Vector2(pq.face, 1))
			draw_texture_rect_region(tex_pets, Rect2(-8, -15, 16, 16), Rect2(pet_f * 16, pq.kind * 16, 16, 16))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif it[1] == 5:
			var hf: Dictionary = it[2]
			var fp := rproj(hf["p"]) - Vector2(0, float(hf.get("h", 0.0)))
			var fa := clampf((HF_LINGER - float(hf["t"])) / 0.6, 0.0, 1.0)
			var fh := (5.0 + 5.0 * absf(sin(battle_t * 7.0 + fp.x * 0.7))) * fa
			draw_rect(Rect2(fp.x - 3, fp.y - 1, 7, 2), Color(0.95, 0.2, 0.05, 0.8 * fa))
			draw_rect(Rect2(fp.x - 2, fp.y - fh * 0.6, 4, fh * 0.6), Color(1.0, 0.5, 0.1, fa))
			draw_rect(Rect2(fp.x - 1, fp.y - fh, 2, fh), Color(1.0, 0.9, 0.35, fa))
		elif it[1] == 6:
			draw_rect(it[2][0], it[2][1])
		elif it[1] == 7:
			var tb: Vector2 = it[2][0]
			var tg: float = it[2][1]
			flame_row(tb.round() + Vector2(0, 2), 30.0 * tg, 20.0 * tg, battle_t * 1.6, 3.0)
			fx(5, tb.x, tb.y)
		else:
			var b: Ball = it[2]
			var bs := proj(b.p)
			fx(4, bs.x, bs.y)
			fx(int(CLS[b.cls]["ball"]), bs.x, bs.y - b.z)
	for q in parts:
		draw_rect(Rect2(roundf(q.p.x), roundf(q.p.y - q.z), q.s, q.s), q.col)
	# the Squire's swipe: a quick white crescent
	for k in kids:
		if k.cls == KNIGHT and k.st == S_THROW and k.st_t < 0.2:
			var kprog := clampf(k.st_t / 0.08, 0.0, 1.0)
			var kbase := k.swing.angle()
			var kfade := 1.0 - clampf((k.st_t - 0.08) / 0.12, 0.0, 1.0)
			for i in int(14 * kprog):
				var kang := kbase + lerpf(-1.1, 1.1, i / 13.0)
				for j in 2:
					var kp := rproj(k.pos + Vector2.from_angle(kang) * (13.0 + j * 4.0)) - Vector2(0, 8)
					draw_rect(Rect2(kp.x, kp.y, 2, 2), Color(1, 1, 1, kfade) if j == 0 else Color(0.6, 0.82, 1.0, kfade))
	# the flaming sideways sweep of the sword
	for k in kids:
		if k.cls == MEPH and k.st == S_THROW and k.st_t < 0.26:
			var prog := clampf(k.st_t / 0.12, 0.0, 1.0)
			var base := k.swing.angle()
			var fadea := 1.0 - clampf((k.st_t - 0.12) / 0.14, 0.0, 1.0)
			for i in int(22 * prog):
				var ang := base + lerpf(-1.35, 1.35, i / 21.0)
				for j in 3:
					var ap := rproj(k.pos + Vector2.from_angle(ang) * (17.0 + j * 5.0) * reach(k)) - Vector2(0, 11)
					var ac := Color(1.0, 0.92, 0.4) if j == 0 else (Color(1.0, 0.5, 0.1) if j == 1 else Color(0.9, 0.12, 0.05))
					ac.a = fadea
					draw_rect(Rect2(ap.x - 1, ap.y - 1, 3, 3), ac)
	# overhead UI: class letter + health for everyone
	for k in kids:
		var ks := rproj(k.pos)
		var hy: float = ks.y - float(CLS[k.cls]["head"]) - 5.0
		if up(k):
			if is_person(k) and (not sh_hostile or k.hp >= k.maxhp):
				continue
			if screen != SC_RESULT and end_t < 0.0:
				var wid := 9 + k.maxhp * 3
				var x0 := ks.x - floorf(wid / 2.0)
				draw_rect(Rect2(x0, hy - 4, 7, 9), c_dark)
				txt(String(CLS[k.cls]["name"])[0], x0 + 1, hy - 3, c_yellow if k.team == 0 else c_cyan)
				for i in k.maxhp:
					var pc := c_dark
					if i < k.hp:
						pc = c_red if k.hp == 1 else c_green
					draw_rect(Rect2(x0 + 9 + i * 3, hy, 2, 2), pc)
				if k.rage:
					draw_rect(Rect2(x0 + 8, hy + 3, 38, 4), c_dark)
					draw_rect(Rect2(x0 + 9, hy + 4, roundf(36.0 * k.rage_t / 30.0), 2), Color(1.0, 0.5, 0.1))
				if k.cls == MEPH and k.hf_cd > 0.0:
					# hellfire recharging
					var cy0 := hy + (8.0 if k.rage else 3.0)
					draw_rect(Rect2(x0 + 8, cy0, 38, 4), c_dark)
					draw_rect(Rect2(x0 + 9, cy0 + 1, roundf(36.0 * (1.0 - k.hf_cd / HF_COOL)), 2), Color(0.95, 0.2, 0.1))
		elif k.st == S_DOWN:
			if k.rev_prog > 0.0:
				draw_rect(Rect2(ks.x - 8, ks.y - 30, 16, 4), c_dark)
				draw_rect(Rect2(ks.x - 7, ks.y - 29, 14 * minf(1.0, k.rev_prog), 2), c_green)
			elif fmod(battle_t, 0.8) < 0.5:
				fx(8, ks.x, ks.y - 30)
	if live and sel != null and up(sel):
		var ss := rproj(sel.pos)
		var top := ss.y - float(CLS[sel.cls]["head"]) - 21.0 + roundf(sin(battle_t * 8.0))
		fx(6, ss.x, top)
		if sel.st == S_CHARGE:
			draw_rect(Rect2(ss.x - 9, ss.y + 3, 18, 4), c_dark)
			draw_rect(Rect2(ss.x - 8, ss.y + 4, 16 * sel.charge, 2), c_yellow if sel.charge < 1.0 else c_red)
		elif sel.cd > 0.0:
			var f2: float = sel.cd / float(CLS[sel.cls]["cd"])
			draw_rect(Rect2(ss.x - 6, ss.y + 3, 12, 3), c_dark)
			draw_rect(Rect2(ss.x - 5, ss.y + 4, 10 * (1.0 - minf(1.0, f2)), 1), c_white)
	for tx: Dictionary in texts:
		var tp: Vector2 = tx["p"]
		# kept whole on the screen, whoever says it and wherever they stand
		var tsx := String(tx["s"])
		var thw := tsx.length() * 3.0 + 4.0
		txts(tsx, clampf(roundf(tp.x), thw, W - thw), clampf(roundf(tp.y - float(tx["t"]) * 14.0), 18.0, 180.0), tx["c"], 1, 1)
	if screen == SC_BATTLE:
		draw_rage_fx()
	draw_hud()
	if mercy and screen == SC_BATTLE and not paused and mercy_t < 6.0:
		# up for five seconds, then gone over the sixth
		var ma := clampf(6.0 - mercy_t, 0.0, 1.0)
		draw_rect(Rect2(0, 30, W, 34), Color(0.2, 0.0, 0.03, 0.82 * ma))
		draw_rect(Rect2(0, 30, W, 1), Color(c_red, ma))
		draw_rect(Rect2(0, 63, W, 1), Color(c_red, ma))
		txto("MEPH ALLOWS NONE TO LIVE", 160, 34, Color(c_red, ma), 2, 1, Color(c_dark, ma))
		if fmod(battle_t, 0.8) < 0.55 or ma < 1.0:
			txt("SLAY YOUR ENEMIES!", 160, 52, Color(c_yellow, ma), 1, 1)
	# banners
	if screen == SC_INTRO:
		draw_rect(Rect2(0, 78, W, 40), Color(0.08, 0.08, 0.2, 0.7))
		if scr_t < 0.9:
			txts("BATTLE %d OF %d" % [level + 1, LEVELS.size()], 160, 82, c_white, 1, 1)
			txto(lv["name"], 160, 94, c_yellow, 2, 1, c_dark)
		else:
			txto("GO!", 160, 86, c_red, 3, 1, c_dark)
	elif live and shelter and sh_intro_t > 0.0 and sh_intro_t < 1.2:
		draw_rect(Rect2(0, 78, W, 30), Color(0.2, 0.0, 0.03, 0.8))
		txto("LEAVE NO ONE STANDING", 160, 86, c_red, 2, 1, c_dark)
	elif live:
		var lab := "ESC: HELP"
		draw_rect(Rect2(0, 0, lab.length() * 6 + 5, 12), Color(0.08, 0.08, 0.2, 0.85))
		txt(lab, 3, 2, c_yellow if level == 0 and battle_t < 16.0 and fmod(battle_t, 1.0) < 0.7 else c_white)
		var lab2 := "INSTINCTS ON" if instincts else "INSTINCTS OFF"
		var x2 := lab.length() * 6 + 7
		draw_rect(Rect2(x2, 0, lab2.length() * 6 + 5, 12), Color(0.08, 0.08, 0.2, 0.85))
		txt(lab2, x2 + 3, 2, c_green if instincts else c_grey)
	if end_t >= 0.0 and screen == SC_RESULT and scr_t > 1.0 and run_over():
		draw_run_summary()
	elif end_t >= 0.0:
		if shelter:
			txto("NOBODY LEFT." if result > 0 else "OVERWHELMED!", 160, 74, c_red if result > 0 else c_blue, 3, 1, c_dark)
		elif result > 0:
			txto("VICTORY!", 160, 70, c_yellow, 4, 1, c_dark)
		else:
			txto("SNOWED UNDER!", 160, 76, c_blue, 3, 1, c_dark)
		if screen == SC_RESULT and fmod(scr_t, 0.9) < 0.6:
			var msg := "CLICK TO TRY AGAIN"
			if result > 0:
				msg = "CLICK FOR THE NEXT FIGHT" if level + 1 < LEVELS.size() and not shelter else "CLICK TO CONTINUE"
			txts(msg, 160, 112, c_white, 1, 1)
	if paused:
		draw_rect(Rect2(0, 0, W, HUD_Y), Color(0.05, 0.05, 0.15, 0.78))
		txto("HOW TO PLAY", 160, 12, c_yellow, 3, 1, c_dark)
		var lines := [
			"LEFT CLICK A RASCAL / 1-5 / TAB: SELECT",
			"HOLD LEFT MOUSE: WIND UP   RELEASE: THROW",
			"A LONGER WIND UP THROWS FARTHER",
			"RIGHT CLICK: MOVE   WASD: WALK",
			"SHIFT+RIGHT CLICK: MOVE WHOLE SQUAD" if not meph_on else "MEPH: CLICK - SWORD   HOLD - HELLFIRE",
			"STAND NEXT TO A FROZEN FRIEND TO THAW THEM",
			"SPACE: INSTINCTS ON/OFF (TEAMMATES ACT ALONE)",
			"POINT AT A PORTRAIT TO SEE WHAT THAT RASCAL DOES",
			"",
			"P PITCHER  L LOBBER  R RUSHER  B BRUISER  C COCOA",
			"",
			"ESC: RESUME   R: RESTART   Q: QUIT TO TITLE",
			"M: MUSIC AND SOUND   F11: FULL SCREEN",
		]
		for i in lines.size():
			txts(lines[i], 160, 42 + i * 11, c_white if i < 8 else c_yellow, 1, 1)
	elif screen == SC_BATTLE:
		draw_tooltip()


func hud_kid_at(p: Vector2) -> Kid:
	for k in kids:
		if Rect2(slot_x(k.team, k.slot), HUD_Y + 3, slot_w(k.team), 27).has_point(p):
			return k
	return null


func draw_tooltip() -> void:
	var k := hud_kid_at(mouse) if mouse.y >= HUD_Y else null  # portraits only: popups on the field get in the way
	if k == null:
		return
	var c: Dictionary = CLS[k.cls]
	var l1: String = c["name"]
	l1 += "  (YOURS)" if k.team == 0 else "  (THEIRS)"
	var l2: String = c["desc"]
	var w := maxi(l1.length(), l2.length()) * 6 + 6
	var x := clampf(mouse.x + 8.0, 1.0, W - w - 1.0)
	var y := clampf(mouse.y - 30.0, 1.0, H - 24.0)
	box(Rect2(x, y, w, 23), Color(0.1, 0.1, 0.22, 0.95), c_yellow if k.team == 0 else c_cyan)
	txt(l1, x + 4, y + 3, c_yellow if k.team == 0 else c_cyan)
	txt(l2, x + 4, y + 13, c_white)


func draw_hud() -> void:
	panel()
	if shelter:
		var left := sh_wave
		for k in kids:
			if is_person(k) and up(k):
				left += 1
		txt("PEOPLE LEFT", 312, HUD_Y + 6, c_white, 1, 2)
		txt(str(left), 312, HUD_Y + 17, c_yellow, 2, 2)
	for k in kids:
		if is_person(k):
			continue
		var x := slot_x(k.team, k.slot)
		var y := HUD_Y + 3.0
		var bgc := Color(0.38, 0.12, 0.17) if k.team == 0 else Color(0.11, 0.17, 0.42)
		var border := c_dark
		if k == sel and screen == SC_BATTLE:
			border = c_yellow
		if not up(k):
			bgc = bgc.darkened(0.45)
		var sw := slot_w(k.team)
		box(Rect2(x, y, sw, 27), bgc, border)
		var c: Dictionary = CLS[k.cls]
		var fr := 0
		var py: int = c["py"]
		if k.st == S_DOWN:
			fr = 8
			py = 4
		elif k.st == S_OUT:
			fr = 9
			py = 14
		var px0 := x + floorf((sw - 18.0) / 2.0) + 1.0
		if k.slain:
			draw_texture_rect_region(tex_fx, Rect2(px0 + 1, y + 2, 16, 16), Rect2(160, 0, 16, 16))
		elif k.cls == MEPH:
			var mpy := 20 if fr == 8 else (37 if fr == 9 else 15)
			draw_texture_rect_region(tex_meph, Rect2(px0, y + 2, 18, 16), Rect2(fr * 64 + 17, mpy, 18, 16))
		else:
			draw_texture_rect_region(tex_kids, Rect2(px0, y + 2, 18, 16), Rect2(fr * 32 + 8, (crow(k.cls) * 2 + k.team) * 32 + py, 18, 16))
		if k.team == 0:
			txts(str(k.slot + 1), x + 2, y + 2, c_yellow if k == sel else c_white)
		txts(String(c["name"])[0], x + sw - 7, y + 2, c_yellow if k.team == 0 else c_cyan)
		if k.revives > 0 and k.st != S_OUT:
			draw_texture_rect_region(tex_fx, Rect2(x + sw - 9, y + 10, 9, 10), Rect2(8 * 16 + 4, 3, 9, 10))
		for i in k.maxhp:
			var pc := Color(0.05, 0.05, 0.1)
			if i < k.hp:
				pc = c_red if k.hp == 1 else c_green
			var pw := 4 if k.maxhp <= 5 else (2 if k.maxhp <= 8 else 1)
			draw_rect(Rect2(x + 2 + i * (pw + 1), y + 21, pw, 3), pc)
	# centre of the bar: who you are controlling right now
	var show: Kid = sel
	if show == null or my_n() >= 5:
		return
	var sc: Dictionary = CLS[show.cls]
	if my_n() <= 3:
		txt(sc["name"], 160, 198, c_yellow, 1, 1)
		txt(sc["desc"], 160, 209, c_white, 1, 1)
	else:
		txt(sc["name"], 160, 204, c_yellow, 1, 1)
