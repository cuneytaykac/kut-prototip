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
