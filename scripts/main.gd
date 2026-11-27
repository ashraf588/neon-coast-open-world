extends Node3D

const CITY_RADIUS := 7
const BLOCK_SIZE := 22.0
const ROAD_WIDTH := 8.0
const PLAYER_SPEED := 7.0
const RUN_MULTIPLIER := 1.65

var player: CharacterBody3D
var camera: Camera3D
var move_dir := Vector2.ZERO
var running := false
var hud_label: Label
var mission_done := false

func _ready() -> void:
    _make_environment()
    _make_city()
    _make_player()
    _make_landmark()
    _make_hud()

func _make_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.75
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 0.85) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, collision := false) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    body.add_child(mesh)
    if collision:
        var shape := CollisionShape3D.new()
        var s := BoxShape3D.new()
        s.size = size
        shape.shape = s
        body.add_child(shape)
    parent.add_child(body)
    return body

func _make_city() -> void:
    var asphalt := _mat(Color(0.105, 0.12, 0.14))
    var sidewalk := _mat(Color(0.62, 0.61, 0.56))
    var grass := _mat(Color(0.15, 0.38, 0.22))
    var palette := [
        Color(0.78, 0.55, 0.36), Color(0.72, 0.76, 0.79),
        Color(0.86, 0.77, 0.57), Color(0.43, 0.62, 0.67),
        Color(0.75, 0.48, 0.52), Color(0.56, 0.65, 0.47)
    ]
    _box(self, Vector3(420, 0.5, 420), Vector3(0, -0.55, 0), grass, true)
    for i in range(-CITY_RADIUS, CITY_RADIUS + 1):
        var p := float(i) * BLOCK_SIZE
        _box(self, Vector3(420, 0.18, ROAD_WIDTH), Vector3(0, -0.22, p), asphalt)
        _box(self, Vector3(ROAD_WIDTH, 0.18, 420), Vector3(p, -0.22, 0), asphalt)
        _box(self, Vector3(420, 0.22, 1.2), Vector3(0, -0.08, p - ROAD_WIDTH/2.0 - 0.8), sidewalk)
        _box(self, Vector3(1.2, 0.22, 420), Vector3(p - ROAD_WIDTH/2.0 - 0.8, -0.08, 0), sidewalk)

    for x in range(-CITY_RADIUS, CITY_RADIUS):
        for z in range(-CITY_RADIUS, CITY_RADIUS):
            var cx := (float(x) + 0.5) * BLOCK_SIZE
            var cz := (float(z) + 0.5) * BLOCK_SIZE
            var h := randf_range(8.0, 25.0)
            if abs(x) < 2 and abs(z) < 2:
                h = randf_range(24.0, 42.0)
            var w := randf_range(9.0, 13.0)
            var d := randf_range(9.0, 13.0)
            var color: Color = palette[randi() % palette.size()]
            var building_mat := _mat(color)
            _box(self, Vector3(w, h, d), Vector3(cx, h/2.0, cz), building_mat, true)
            # Contrasting rooftop cap and simple front windows.
            _box(self, Vector3(w + 0.25, 0.35, d + 0.25), Vector3(cx, h + 0.18, cz), _mat(Color(0.18, 0.22, 0.27)))
            var window_mat := _mat(Color(0.22, 0.55, 0.68), 0.28)
            for floor_i in range(1, int(h / 3.5)):
                for side_i in range(2):
                    var wx := cx + (-w*0.25 if side_i == 0 else w*0.25)
                    _box(self, Vector3(1.5, 1.0, 0.12), Vector3(wx, floor_i*3.3, cz - d/2.0 - 0.07), window_mat)

    # Coastal water and sandy promenade on the east edge.
    _box(self, Vector3(80, 0.3, 420), Vector3(190, -0.35, 0), _mat(Color(0.04, 0.43, 0.62), 0.25))
    _box(self, Vector3(12, 0.25, 420), Vector3(145, -0.12, 0), _mat(Color(0.83, 0.72, 0.52)))
    for i in range(-8, 9):
        var palm := Node3D.new()
        palm.position = Vector3(139, 0, i * 22.0)
        add_child(palm)
        var trunk := MeshInstance3D.new()
        var cyl := CylinderMesh.new()
        cyl.top_radius = 0.22
        cyl.bottom_radius = 0.38
        cyl.height = 5.5
        trunk.mesh = cyl
        trunk.position.y = 2.75
        trunk.material_override = _mat(Color(0.38, 0.23, 0.12))
        palm.add_child(trunk)
        for a in range(5):
            var leaf := MeshInstance3D.new()
            var leaf_mesh := BoxMesh.new()
            leaf_mesh.size = Vector3(0.35, 0.12, 3.4)
            leaf.mesh = leaf_mesh
            leaf.position = Vector3(0, 5.3, 0)
            leaf.rotation.y = a * TAU / 5.0
            leaf.rotation.x = -0.25
            leaf.material_override = _mat(Color(0.12, 0.38, 0.17))
            palm.add_child(leaf)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1.2, 0)
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    var body_mesh := MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.material_override = _mat(Color(0.12, 0.22, 0.72))
    body_mesh.position.y = 0.95
    player.add_child(body_mesh)
    var shape := CollisionShape3D.new()
    var cap_shape := CapsuleShape3D.new()
    cap_shape.radius = 0.48
    cap_shape.height = 1.9
    shape.shape = cap_shape
    shape.position.y = 0.95
    player.add_child(shape)
    add_child(player)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5.5, 9)
    camera.rotation_degrees = Vector3(-22, 0, 0)
    camera.current = true
    player.add_child(camera)

func _make_landmark() -> void:
    var sign_body := _box(self, Vector3(8, 3.2, 0.35), Vector3(0, 5.5, -28), _mat(Color(0.08, 0.13, 0.2)))
    var title := Label3D.new()
    title.text = "NEON COAST"
    title.font_size = 64
    title.position = Vector3(0, 5.6, -27.75)
    title.modulate = Color(0.2, 0.95, 1.0)
    add_child(title)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(300, 74)
    layer.add_child(panel)
    hud_label = Label.new()
    hud_label.text = "NEON COAST  |  Explore the city\nMission: Reach the coastal boulevard"
    hud_label.add_theme_font_size_override("font_size", 18)
    panel.add_child(hud_label)

    _add_control(layer, "▲", Vector2(-130, -225), Vector2(68, 68), "up")
    _add_control(layer, "▼", Vector2(-130, -85), Vector2(68, 68), "down")
    _add_control(layer, "◀", Vector2(-200, -155), Vector2(68, 68), "left")
    _add_control(layer, "▶", Vector2(-60, -155), Vector2(68, 68), "right")
    _add_control(layer, "RUN", Vector2(-320, -85), Vector2(100, 62), "run")
    _add_control(layer, "ACTION", Vector2(-320, -15), Vector2(100, 62), "action")

func _add_control(layer: CanvasLayer, caption: String, offset: Vector2, size: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = size
    b.anchor_left = 1.0
    b.anchor_right = 1.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.position = offset
    b.add_theme_font_size_override("font_size", 20)
    layer.add_child(b)
    if action in ["up", "down", "left", "right", "run"]:
        b.button_down.connect(func(): _set_control(action, true))
        b.button_up.connect(func(): _set_control(action, false))
    else:
        b.pressed.connect(_action_pressed)

func _set_control(action: String, pressed: bool) -> void:
    match action:
        "up": move_dir.y = -1.0 if pressed else (0.0 if move_dir.y == -1.0 else move_dir.y)
        "down": move_dir.y = 1.0 if pressed else (0.0 if move_dir.y == 1.0 else move_dir.y)
        "left": move_dir.x = -1.0 if pressed else (0.0 if move_dir.x == -1.0 else move_dir.x)
        "right": move_dir.x = 1.0 if pressed else (0.0 if move_dir.x == 1.0 else move_dir.x)
        "run": running = pressed

func _action_pressed() -> void:
    if player.global_position.distance_to(Vector3(130, 0, 0)) < 24:
        mission_done = true
        hud_label.text = "MISSION COMPLETE!\nCoastal boulevard reached. Explore freely."
    else:
        hud_label.text = "MISSION: Reach the coastal boulevard\nFollow the road toward the beach."

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var direction := Vector3(move_dir.x, 0, move_dir.y)
    if direction.length() > 1.0:
        direction = direction.normalized()
    var speed := PLAYER_SPEED * (RUN_MULTIPLIER if running else 1.0)
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 22.0 * delta
    else:
        player.velocity.y = 0.0
    player.move_and_slide()
    if direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), delta * 8.0)
    if not mission_done and player.global_position.x > 125:
        mission_done = true
        hud_label.text = "MISSION COMPLETE!\nCoastal boulevard reached. Explore freely."
