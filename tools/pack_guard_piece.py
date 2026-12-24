"""Savunan Körmös'ün dağ parçası: klip katmanlarının düzenini data/enemies/kormos_guard_piece.tres'e yazar.
Kaynak: art_src/enemies/kul_bozkiri/kormos/anim/savunma/omuz_demiri_secenek/dag_paket/iron_<klip>.json (yalnız okunur).
Resimlere dokunmaz; onları Karakter'in aracı (kormos_dag.py) kurar. Depo kökünden: python -B tools/pack_guard_piece.py"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = "art_src/enemies/kul_bozkiri/kormos/anim/savunma/omuz_demiri_secenek/dag_paket"
TARGET = "data/enemies/kormos_guard_piece.tres"
# (klip, Figure altındaki düğüm, parçanın geriye yatık durduğu kareler: kod_notu.md "Kırılma")
CLIPS = [("idle", "Stance", []), ("walk", "Walk", []), ("settle", "Settle", []), ("attack", "Attack", [2, 3, 4, 5]),
		("hurt", "Hurt", []), ("parry_reel", "Reel", [0, 1, 2, 3, 4])]


def main(source_root=ROOT, target_root=ROOT):
	head = ['[gd_resource type="Resource" script_class="GuardPiece" format=3]', "",
			'[ext_resource type="Script" path="res://scripts/data/guard_piece.gd" id="piece"]',
			'[ext_resource type="Script" path="res://scripts/data/guard_piece_clip.gd" id="clip"]']
	body = []
	for name, node, laid in CLIPS:
		with open(os.path.join(source_root, SOURCE, "iron_%s.json" % name), encoding="utf8") as file:
			data = json.load(file)
		assert len(data["omuz"]) == data["kareler"], name
		for kind in ("", "_glow"):
			assert os.path.exists(os.path.join(target_root, "assets/character/kormos/guard/iron_%s%s.png" % (name, kind))), name
			head.append('[ext_resource type="Texture2D" path="res://assets/character/kormos/guard/iron_%s%s.png" id="%s%s"]' % (name, kind, name, kind))
		body += ["", '[sub_resource type="Resource" id="clip_%s"]' % name, 'script = ExtResource("clip")', 'pose = NodePath("%s")' % node,
				'stone = ExtResource("%s")' % name, 'glow = ExtResource("%s_glow")' % name,
				"hframes = %d" % data["hframes"], "vframes = %d" % data["vframes"], "offset = Vector2(%d, %d)" % tuple(data["offset"]),
				"shoulders = PackedVector2Array(%s)" % ", ".join("%d, %d" % tuple(point) for point in data["omuz"]),
				"laid = PackedInt32Array(%s)" % ", ".join(str(frame) for frame in laid)]
	body += ["", "[resource]", 'script = ExtResource("piece")',
			'clips = Array[ExtResource("clip")]([%s])' % ", ".join('SubResource("clip_%s")' % name for name, _node, _laid in CLIPS), ""]
	with open(os.path.join(target_root, TARGET), "w", encoding="utf8", newline="\n") as file:
		file.write("\n".join(head + body))
	print(TARGET, len(CLIPS), "klip")


if __name__ == "__main__":
	main(*sys.argv[1:3]) if len(sys.argv) > 1 else main()
