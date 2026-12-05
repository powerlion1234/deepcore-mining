
extends Node2D

const Mining = preload("res://scripts/mining.gd")

const BLOCK_SIZE = 48
const WORLD_WIDTH = 40
const WORLD_HEIGHT = 35

var player_pos := Vector2(480, 150)
var velocity := Vector2.ZERO
var gravity := 900.0
var move_speed := 230.0
var facing := 1

var inventory = {
    "Dirt": 0,
    "Coal": 0,
    "Copper": 0,
    "Iron": 0
}

var blocks = {}
var mining_system = Mining.new()

var camera: Camera2D
var hud: CanvasLayer
var inventory_label: Label
var depth_label: Label
var status_label: Label

var left_pressed := false
var right_pressed := false

func _ready():
    generate_world()
    create_player_camera()
    create_hud()
    update_hud()

func generate_world():
    for x in range(WORLD_WIDTH):
        for y in range(WORLD_HEIGHT):
            if y < 3:
                continue

            var type = "Dirt"

            if y > 8 and randf() < 0.18:
                type = "Coal"
            if y > 14 and randf() < 0.14:
                type = "Copper"
            if y > 22 and randf() < 0.12:
                type = "Iron"

            blocks[Vector2i(x, y)] = type

func create_player_camera():
    camera = Camera2D.new()
    add_child(camera)
    camera.position = player_pos
    camera.zoom = Vector2(1.0, 1.0)
    camera.enabled = true

func create_hud():
    hud = CanvasLayer.new()
    add_child(hud)

    inventory_label = Label.new()
    inventory_label.position = Vector2(20, 15)
    inventory_label.add_theme_font_size_override("font_size", 19)
    hud.add_child(inventory_label)

    depth_label = Label.new()
    depth_label.position = Vector2(20, 90)
    depth_label.add_theme_font_size_override("font_size", 18)
    hud.add_child(depth_label)

    status_label = Label.new()
    status_label.position = Vector2(20, 120)
    status_label.add_theme_font_size_override("font_size", 17)
    hud.add_child(status_label)

    var left = make_button("◀", Vector2(30, 390))
    left.button_down.connect(func(): left_pressed = true)
    left.button_up.connect(func(): left_pressed = false)

    var right = make_button("▶", Vector2(115, 390))
    right.button_down.connect(func(): right_pressed = true)
    right.button_up.connect(func(): right_pressed = false)

    var mine = make_button("MINE", Vector2(790, 390))
    mine.pressed.connect(mine_nearest_block)

func make_button(text_value: String, pos: Vector2) -> Button:
    var button = Button.new()
    button.text = text_value
    button.position = pos
    button.size = Vector2(95, 75)
    button.add_theme_font_size_override("font_size", 22)
    hud.add_child(button)
    return button

func _physics_process(delta):
    var direction = 0

    if left_pressed:
        direction -= 1

    if right_pressed:
        direction += 1

    if Input.is_key_pressed(KEY_A):
        direction -= 1
    if Input.is_key_pressed(KEY_D):
        direction += 1

    velocity.x = direction * move_speed
    velocity.y += gravity * delta

    player_pos += velocity * delta

    var floor_y = 144.0

    if player_pos.y > floor_y:
        player_pos.y = floor_y
        velocity.y = 0

    player_pos.x = clamp(
        player_pos.x,
        20.0,
        WORLD_WIDTH * BLOCK_SIZE - 20.0
    )

    camera.position = player_pos
    queue_redraw()

    depth_label.text = "DEPTH: " + str(int(max(0, player_pos.y - 144) / 10)) + "m"

func mine_nearest_block():
    var player_tile = Vector2i(
        int(player_pos.x / BLOCK_SIZE),
        int(player_pos.y / BLOCK_SIZE)
    )

    var target = player_tile + Vector2i(facing, 1)

    if not blocks.has(target):
        target = player_tile + Vector2i(0, 1)

    if not blocks.has(target):
        status_label.text = "No block in reach!"
        return

    var ore = mining_system.mine_block(blocks, target)

    if ore != "":
        inventory[ore] = inventory.get(ore, 0) + 1
        status_label.text = "Mined: " + ore
        update_hud()

func update_hud():
    inventory_label.text = (
        "DEEPCORE\n"
        + "Dirt: " + str(inventory["Dirt"])
        + " | Coal: " + str(inventory["Coal"])
        + " | Copper: " + str(inventory["Copper"])
        + " | Iron: " + str(inventory["Iron"])
    )

func _draw():
    var start_x = int(camera.position.x / BLOCK_SIZE) - 12
    var end_x = start_x + 25

    for x in range(max(0, start_x), min(WORLD_WIDTH, end_x)):
        for y in range(WORLD_HEIGHT):
            var tile = Vector2i(x, y)

            if not blocks.has(tile):
                continue

            var pos = Vector2(x, y) * BLOCK_SIZE

            if abs(pos.y - camera.position.y) > 500:
                continue

            var color = Color("#594333")

            match blocks[tile]:
                "Coal":
                    color = Color("#34343c")
                "Copper":
                    color = Color("#b96c42")
                "Iron":
                    color = Color("#929aa4")

            draw_rect(
                Rect2(pos, Vector2(BLOCK_SIZE - 2, BLOCK_SIZE - 2)),
                color
            )

            if blocks[tile] != "Dirt":
                draw_circle(
                    pos + Vector2(24, 24),
                    7,
                    Color("#e9d8b0")
                )

    draw_rect(
        Rect2(player_pos - Vector2(15, 25), Vector2(30, 40)),
        Color("#55b9d5")
    )

    draw_rect(
        Rect2(player_pos + Vector2(-12, 12), Vector2(24, 8)),
        Color("#263b54")
    )
