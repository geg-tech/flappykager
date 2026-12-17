extends CharacterBody2D

signal died
#a signal that we can send to other nodes, or to this node- this lets the main scene know santa has crashed

const SPEED = 500.0
#how fast santa flies forwards. change me!!

const GRAVITY = 1500.0
#how strongly santa gets pulled down

const FLAP_STRENGTH = -600.0
#negative because UP is negative y in godot (i know, it's weird)

var started = false
#we're gonna wait for the very first jump before anything moves, so you have time to get ready

var alive = true

#make a random number generator cuz funny
var rng = RandomNumberGenerator.new()

#make sound effect
@onready var rawrxd = $rawr
@onready var almostalmost = $almostalmost


func _physics_process(delta: float) -> void:
	if not alive:
		return
		#if we're dead, don't do anything at all

	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH * rng.randf_range(0.5,1.2)
		#multiply flap strength by a random number cuz funny
		velocity.x = SPEED *rng.randf_range(0.5,1.2)
		#play funny sound when you jump
		rawrxd.play()
		
		started = true
		#we SET the y velocity here instead of adding to it, so all of the jumps seem the same

	if not started:
		return

	
	velocity.y += GRAVITY * delta
	#gravity adds to our downwards speed every single frame
	move_and_slide()

	#tilt santa's sprite up when he jumps and down when he falls
	#(we rotate the sprite and not the whole player, otherwise our collision shape would spin too!)
	$Sprite2D.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

	if get_slide_collision_count() > 0:
		die()
		almostalmost.play()
		#move_and_slide keeps count of everything santa bumped into this frame.
		#if that number isn't zero, he hit something

func die() -> void:
	alive = false
	died.emit()
