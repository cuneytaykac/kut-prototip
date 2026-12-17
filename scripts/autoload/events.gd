extends Node
## R3 — Olay yolu (event-bus, autoload: Events)
## Node'lar birbirini grup sorgusuyla aramak yerine bu sinyaller üzerinden haberleşir.
## Burada mantık yoktur, sadece sinyal tanımları vardır (yayanlar ve dinleyenler başka script'lerde).
@warning_ignore_start("unused_signal")

signal run_started
signal player_died
signal player_health_changed(hp: int, max_hp: int)
signal kut_sparks_changed(amount: int)
signal corruption_changed(value: int, tier: int)
signal kut_essence_changed(amount: int)
signal totems_changed
signal enemy_killed(entity_iid: String)
signal room_entered(room_id: String, title: String)
signal totem_choice_requested(title: String)
signal screen_shake_requested(strength: float, duration: float)

## 4.9 — Büyük İye (boss)
signal boss_awakened(display_name: String, layer: int, layer_max: int)
signal boss_layer_changed(layer: int, layer_max: int)
signal boss_purify_window(ratio: float)   ## 1 → 0 pencere süresi; -1 = pencere kapandı
signal boss_message(text: String)
signal boss_purified

## 4.10 — Diyalog ve bölüm sonu
signal dialog_requested(dialog: DialogData)
signal dialog_finished(dialog: DialogData)
signal chapter_completed(kut_essence_gained: int)
signal new_run_requested

## Menüler
signal run_abandon_requested(to_main_menu: bool)   ## Duraklatma: koşudan çık (ölüm gibi biter)
