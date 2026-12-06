class_name AttackCommand
extends "res://scripts/commands/command.gd"

func execute(character: CharacterBody2D) -> void:
	character.call("attack")
