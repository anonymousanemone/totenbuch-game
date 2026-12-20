## The Journal's catalog (each level's journals.json): its cards and their members, what a click records, the green flash of the button.
extends SceneTree
const DESCRIPTIONS := preload("res://scripts/descriptions.gd")
var failures: Array[String] = []
func _initialize() -> void:
	_run.call_deferred()
func expect(value: bool, label: String) -> void:
	print(("PASS " if value else "FAIL ") + label)
	if not value:
		failures.append(label)
func frames(count := 4) -> void:
	for i in count:
		await process_frame


func _run() -> void:
	_catalogs()
	await _recording()
	await _prologue()
	await _procession()
	await _dangers()
	await _survival()
	print("JOURNAL REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)


## Every level that has a journals.json: its cards are well formed, and no registry holds a journal hook any more.
func _catalogs() -> void:
	var counts := {"prologue": 6, "procession": 1, "dangers": 10, "survival": 1}
	for key in counts:
		var catalog = DESCRIPTIONS.new(key)
		expect(catalog.cards.size() == counts[key] and catalog.journal_total() == counts[key], "%s: journal_total is the number of cards in journals.json (%d)" % [key, counts[key]])
		var claimed := {}
		var sound := true
		for card_id in catalog.cards:
			var card: Dictionary = catalog.cards[card_id]
			sound = sound and card.get("members") is Array
			for member in card.get("members", []):
				sound = sound and catalog.entries.has(member) and not claimed.has(member) and catalog.card_of(member) == card_id
				claimed[member] = card_id
			var paths: Array = [card.get("picture", "")]
			paths.append_array(card.get("pictures", {}).values())
			for path: String in paths:
				sound = sound and not path.is_empty() and load("res://assets/%s/%s" % [key, path]) is Texture2D
			sound = sound and not card.has("crop")
			sound = sound and (not card.has("title") or not str(card.title).is_empty())
		expect(sound, "%s: cards have unique registry members and valid image paths" % key)
		var hooks := false
		for entry in catalog.entries.values():
			hooks = hooks or entry.has("journal") or entry.has("journal_card")
		expect(not hooks, "%s: the registry holds no journal or journal_card key" % key)
	var cosmos = DESCRIPTIONS.new("cosmos")
	expect(cosmos.cards.is_empty() and cosmos.journal_total() > 0 and cosmos.card_of("inscriptions_vii") == "inscriptions_vii",
		"a level with no journals.json keeps the old rule: each entry is its own card")
	var procession = DESCRIPTIONS.new("procession")
	var states: Dictionary = procession.cards.standards.states
	expect(["mixed", "ordered", "told"].all(func(state: String) -> bool: return states.get(state, "") is String and not states[state].is_empty()),
		"the standards card has a text for mixed, ordered and told")
	var prologue = DESCRIPTIONS.new("prologue")
	expect(prologue.card_of("spell151ab_mummy_left") == "mummiform" and prologue.card_of("spell151de_mummy_right") == "mummiform",
		"both pairs of mummiforms are one card")
	expect(prologue.card_of("spell154_bier") == "mummy_bier" and prologue.card_of("spell151c_mummy") == "mummy_bier", "the mummy and its bier are one card")
	expect(prologue.card_of("spell151ab_anubis") == "spell151ab_anubis" and prologue.card_of("spell152_seated_man") == "", "a figure with no card records none")


## A new or changed entry flashes the Journal button green and flies nothing; the same entry again does neither; no count shows.
func _recording() -> void:
	var level = load("res://scenes/procession.tscn").instantiate()
	root.add_child(level)
	level.hud.dismiss_intro()
	level.set_process(false)
	level.avatar.set_process(false)
	await frames(3)
	var hud = level.hud
	var image := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var tex := ImageTexture.create_from_image(image)
	var before: int = hud._root.get_child_count()
	hud.add_journal_entry("One", "first", tex, "t/one")
	expect(hud._root.get_child_count() == before, "a new entry flies nothing")
	expect(hud._journal_flash != null and hud._journal_flash.is_valid(), "and the button flashes")
	await create_timer(hud.JOURNAL_FLASH * 0.5).timeout
	var button := hud._journal_box.get_child(0) as TextureButton
	var word := hud._journal_box.get_child(1) as Label
	var pulse: Color = word.get_theme_color("font_color")
	expect(pulse.g > pulse.r, "the flash is the success green, not red")
	hud._stop_journal_flash()
	hud.add_journal_entry("One", "first", tex, "t/one")
	expect(hud._journal_flash == null, "recording an entry as it already is flashes nothing")
	hud.add_journal_entry("One", "changed", tex, "t/one")
	expect(hud._journal_flash != null and hud._journal_flash.is_valid(), "an entry whose text changed flashes the button again")
	expect(hud._journal_title.text == "JOURNAL" and (hud._journal_box.get_child(1) as Label).text == "journal", "no count anywhere: the page says Journal and the button says journal")
	await create_timer(hud.JOURNAL_FLASH * hud.JOURNAL_FLASHES + 0.2).timeout
	expect(button.self_modulate == Color.WHITE, "the flash ends with the button in its own colour")
	hud.flash_journal()
	hud.reset_view()
	expect(hud._journal_flash == null and button.self_modulate == Color.WHITE, "a restart puts a flash out")
	level.free()
	var bare = load("res://scenes/cosmos.tscn").instantiate()
	root.add_child(bare)
	await frames(3)
	var count: int = bare.hud._root.get_child_count()
	bare.hud.flash_journal()
	expect(bare.hud._journal_box == null and bare.hud._root.get_child_count() == count, "a level with no Journal button flashes nothing")
	bare.free()
	await frames(2)


func _prologue() -> void:
	var scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	var hud = scene.hud
	var meta: Dictionary = scene._descriptions.cards.mummiform
	scene.record("spell151ab_mummy_left")
	expect(scene.journal == ["mummiform"] and hud._journal_entries.has("prologue/mummiform"), "the first click on a mummiform records the mummiform card")
	var entry: Dictionary = hud._journal_entries["prologue/mummiform"]
	expect(entry.name == meta.title and entry.text == meta.text, "its title and text are the card's own, not the figure's")
	var picture: Texture2D = entry.picture.texture
	expect(picture == load("res://assets/prologue/" + meta.picture) and picture.get_size() == scene.figures["spell151ab_mummy_left"].texture.get_size(),
		"its picture is the card's image file, and shows the whole mummiform, not a cut of its head")
	expect(hud._journal_flash != null, "the new card flashes the button")
	hud._stop_journal_flash()
	scene.record("spell151ab_mummy_right")
	expect(scene.journal == ["mummiform"] and hud._journal_flash == null, "the other mummiform is the same card: no second entry, no second flash")
	scene.record("spell151ab_anubis")
	expect(scene.journal == ["mummiform", "spell151ab_anubis"] and hud._journal_entries["prologue/spell151ab_anubis"].name == scene._descriptions.cards.spell151ab_anubis.title,
		"Anubis is a card of his own, with his own title")
	var shown: Texture2D = hud._journal_entries["prologue/spell151ab_anubis"].picture.texture
	expect(shown.get_size() == scene.bounds("spell151ab_anubis").size.ceil(),
		"his picture is Anubis with his shrine: as big as his drawing, which holds the shrine too")
	expect(hud._journal_title.text == "JOURNAL", "the page shows no count")
	hud.toggle_journal(true)
	var close_click := InputEventMouseButton.new()
	close_click.button_index = MOUSE_BUTTON_LEFT
	close_click.pressed = true
	hud._journal_close.gui_input.emit(close_click)
	expect(hud._journal_close.mouse_filter == Control.MOUSE_FILTER_STOP and not hud._journal_page.visible, "a click on the page's [esc] closes the Journal")
	# the 151de pair says the same thing again: the card is not added twice, and the button flashes to say it was read again
	scene.balance_done = true
	for beard in scene.BEARDS:
		scene._pieces[beard].locked_in_place = true      # the 151de mummiforms read as drawn only once they wear their beards
	hud._stop_journal_flash()
	scene.record("spell151ab_mummy_left")
	expect(hud._journal_flash == null, "a click on a mummiform that is not in 151de's list flashes nothing")
	scene.record("spell151de_mummy_left")
	expect(scene.journal.count("mummiform") == 1 and hud._journal_flash != null, "151de's mummiform is the same card, and the button flashes for it")
	scene.record("spell151c_mummy")
	expect(scene.journal.count("mummy_bier") == 1, "the 151c mummy and bier are recorded as one card")
	var together: Texture2D = hud._journal_entries["prologue/mummy_bier"].picture.texture
	var drawn: Vector2 = scene.bounds("spell151c_mummy").size.ceil()
	expect(absf(together.get_size().x - drawn.x) <= 1.0 and absf(together.get_size().y - drawn.y) <= 1.0
		and together.get_size().y > scene.figures["spell151c_mummy"].texture.get_size().y,
		"its picture is the mummy on its bier: as big as the two drawings together (to within a pixel), not the mummy alone")
	hud._stop_journal_flash()
	scene.turn_done = true
	scene.record("spell154_mummy")
	expect(scene.journal.count("mummy_bier") == 1 and hud._journal_flash != null, "the turned mummy at 154 is the 151c card again, and the button flashes")
	scene.free()
	await frames(2)

	scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	hud = scene.hud
	scene.record("spell151c_isis")
	expect(scene.journal.is_empty() and hud._text == scene._descriptions.text("spell151c_isis"), "a goddess without her signs is read, not recorded")
	expect(scene.SIGNS.keys().filter(func(id: String) -> bool: return scene.SIGNS[id] == "spell151c_isis").size() == 2, "each goddess has two signs")
	var isis_signs: Array = scene.SIGNS.keys().filter(func(id: String) -> bool: return scene.SIGNS[id] == "spell151c_isis")
	scene._drop_sign(scene._descriptions.sprite_bounds(scene._imprints[isis_signs[0]]).get_center(), {"id": isis_signs[0]})
	expect(scene.journal.is_empty(), "one of her signs back is not enough")
	scene._drop_sign(scene._descriptions.sprite_bounds(scene._imprints[isis_signs[1]]).get_center(), {"id": isis_signs[1]})
	expect(scene.journal == ["spell151c_isis"] and hud._journal_flash != null, "both of her signs back: Isis is recorded, and the button flashes")
	expect(not scene.signs_done, "Nephthys, still short of her signs, is not")
	scene._complete_signs()
	expect(scene.signs_done and scene.journal.count("spell151c_isis") == 1 and scene.journal.count("spell151c_nephthys") == 1, "all the signs back records both goddesses once")
	scene._complete_signs()
	expect(scene.journal.size() == 2, "completing again records nothing more")
	scene.record("spell151c_mummy")
	expect(scene.journal.count("mummy_bier") == 1 and scene.journal.size() == 3, "the 151c mummy and bier are one card: three cards at 151c")
	scene.record("spell152_kneeling_woman")
	for id in ["spell151c_isis", "spell151c_nephthys", "spell152_kneeling_woman"]:
		var path: String = scene._descriptions.cards[id].get("picture", "")
		var recorded: Dictionary = hud._journal_entries.get("prologue/" + id, {})
		expect(not path.is_empty() and not recorded.is_empty() and recorded.picture.texture == load("res://assets/prologue/" + path),
			"%s records the texture named in the Journal catalog" % id)
	scene.free()
	await frames(2)


func _procession() -> void:
	var level = load("res://scenes/procession.tscn").instantiate()
	root.add_child(level)
	level.hud.dismiss_intro()
	level.set_process(false)
	level.avatar.set_process(false)
	await frames(3)
	var hud = level.hud
	var card: Dictionary = level._descriptions.cards.standards
	var states: Dictionary = card.states
	var fixed: Texture2D = load("res://assets/procession/" + card.picture)
	var key := "procession/standards"
	level._journal_bearers()
	expect(level.journal == ["standards"] and hud._journal_entries[key].text == states.mixed, "a bearer's click records the standards card, in its mixed state")
	expect(hud._journal_flash != null, "and the button flashes")
	var mixed: PackedByteArray = hud._journal_entries[key].picture.texture.get_image().get_data()
	var first_id: String = level.slot[level.POLES[0]]
	var first: Image = load("res://assets/procession/" + card.pictures[first_id]).get_image()
	first.convert(Image.FORMAT_RGBA8)
	var row: Image = hud._journal_entries[key].picture.texture.get_image()
	var first_rect := Rect2i(0, row.get_height() - first.get_height(), first.get_width(), first.get_height())
	var expected_first := Image.create(first.get_width(), first.get_height(), false, Image.FORMAT_RGBA8)
	expected_first.blend_rect(first, Rect2i(Vector2i.ZERO, first.get_size()), Vector2i.ZERO)
	expect(row.get_region(first_rect).get_data() == expected_first.get_data(), "the mixed row starts with the catalog picture of the standard on the first pole")
	hud._stop_journal_flash()
	level._journal_bearers()
	expect(level.journal.size() == 1 and hud._journal_flash == null, "another bearer is the same card, with no second flash")
	level._add_journal(level._lector)
	expect(level.journal == ["standards"] and hud._journal_entries[key].text == states.ordered, "the lector heard after the bearers: the card tells the right order")
	var ordered: Texture2D = hud._journal_entries[key].picture.texture
	expect(ordered == fixed and ordered.get_image().get_data() != mixed, "hearing the lector swaps the mixed row for the fixed illustration")
	expect(hud._journal_title.text == "JOURNAL", "the page shows no count")
	level.reset()
	expect(level.journal.is_empty() and hud._journal_entries.is_empty(), "a restart empties the Journal")
	level._add_journal(level._lector)
	expect(level.journal == ["standards"] and hud._journal_entries[key].text == states.told, "the lector heard first: the card says only what he told")
	expect(hud._journal_entries[key].picture.texture == fixed, "hearing the lector first also uses the fixed illustration")
	level._journal_bearers()
	expect(hud._journal_entries[key].text == states.ordered, "the bearers clicked after him: the same card turns to the right order")
	level.free()
	await frames(2)


func _dangers() -> void:
	var d = load("res://scenes/dangers.tscn").instantiate()
	root.add_child(d)
	d.hud.dismiss_intro()
	d.set_process(false)
	d.avatar.set_process(false)
	await frames(3)
	var hud = d.hud
	d._record_actor("c31b")
	var crocs: Dictionary = d._descriptions.cards.e31
	expect(hud._journal_entries["dangers/e31"].picture.texture == load("res://assets/dangers/" + crocs.pictures.c31b),
		"reading a crocodile uses the catalog picture for the creature clicked")
	d._stats["e31"] = {"attempts": 3, "time": 192.0}
	d._journal_fight("e31")
	var entry: Dictionary = hud._journal_entries["dangers/e31"]
	expect(d.journal == ["e31"] and entry.text.ends_with(d._stats_text(d._stats.e31)), "a fought creature's card holds its description, then its attempts and total time")
	expect(entry.picture.texture == load("res://assets/dangers/" + crocs.picture), "the fight summary uses the card's default picture")
	expect(hud._journal_flash != null, "its card flashes the button when the fight starts")
	hud._stop_journal_flash()
	d._stats["e31"].attempts = 4
	d._stats["e31"].time = 250.0
	d._journal_fight("e31")
	expect(d.journal.size() == 1 and hud._journal_entries["dangers/e31"].text.ends_with(d._stats_text(d._stats.e31)) and hud._journal_flash != null,
		"a later fight updates the same card, and the button flashes for the change")
	d._stats["e34"] = {"attempts": 1, "time": 5.0}
	d._journal_fight("e34")
	expect(d._descriptions.card_of("e34") == "" and d.journal.size() == 1, "a fight with no card in journals.json records none")
	expect(d._descriptions.journal_total() == 10 and hud._journal_title.text == "JOURNAL", "the level has ten cards, and the page shows no count")
	d.free()
	await frames(2)


## Survival: the Journal button is there, and its one entry is the was-sceptres, written when he takes them.
func _survival() -> void:
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	var hud = scene.hud
	var card: Dictionary = scene._descriptions.cards.spell43_sceptres
	expect(hud._journal_box != null, "survival: the Journal button is there")
	scene.record("spell47_bird_shrine")
	scene.record("spell45_mummy")
	expect(scene.journal.is_empty() and hud._journal_entries.is_empty(), "survival: clicking figures records nothing")
	scene._take_sceptres()
	expect(scene.journal == ["spell43_sceptres"] and hud._journal_entries.has("survival/spell43_sceptres"), "survival: taking the was-sceptres records the one entry")
	var entry: Dictionary = hud._journal_entries["survival/spell43_sceptres"]
	expect(entry.name == card.title and entry.text == card.text, "survival: its title and text are the card's own")
	expect(entry.picture.texture == load("res://assets/survival/" + card.picture), "taking the was-sceptres uses the catalog picture")
	expect(hud._journal_flash != null, "survival: the new entry flashes the button")
	hud._stop_journal_flash()
	scene.record("spell43_osiris")
	expect(scene.journal.size() == 1 and hud._journal_entries.size() == 1, "survival: the Journal still holds that one entry after other clicks")
	scene.free()
	await frames(2)
