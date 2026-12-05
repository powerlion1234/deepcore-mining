
extends RefCounted

func mine_block(blocks: Dictionary, position: Vector2i) -> String:
    if not blocks.has(position):
        return ""

    var ore = str(blocks[position])
    blocks.erase(position)

    return ore
