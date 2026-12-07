extends GdUnitTestSuite
## Tests for the credits on the title screen.


func test_credits_button_opens_and_back_closes() -> void:
	var title := scene_runner("res://scenes/ui/title_screen.tscn").scene()
	var panel := title.get_node("%CreditsPanel") as CreditsPanel
	assert_bool(panel.visible).is_false()
	(title.get_node("%CreditsButton") as Button).pressed.emit()
	assert_bool(panel.visible).is_true()
	# Otherwise Tab could reach Quit behind the credits.
	assert_bool((title.get_node("%QuitButton") as Button).is_visible_in_tree()).is_false()
	(panel.get_node("%BackButton") as Button).pressed.emit()
	assert_bool(panel.visible).is_false()
	assert_bool((title.get_node("%CreditsButton") as Button).has_focus()).is_true()


## Creative Commons "BY" licenses require a credit players can see.
func test_every_asset_that_needs_attribution_is_credited_in_game() -> void:
	var title := scene_runner("res://scenes/ui/title_screen.tscn").scene()
	var text := (title.get_node("%CreditsPanel").get_node("%Text") as RichTextLabel).get_parsed_text()
	var checked := 0
	for line in FileAccess.get_file_as_string("res://assets/CREDITS.md").split("\n"):
		if not line.contains("CC BY"):
			continue
		# | File(s) | Author | Source URL | License | Added by |
		var author := line.split("|")[2].strip_edges()
		assert_str(text).contains(author)
		checked += 1
	assert_int(checked).is_greater(0)
