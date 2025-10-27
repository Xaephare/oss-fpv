extends CharacterBody3D

const MAX_THRUST = 45.0
const MAX_ANGULAR_SPEED = 10.0 # radians/s for pitch, roll, yaw
const DRAG = 4.0

var thrust: float = 0.0
var angular_velocity := Vector3.ZERO # pitch, yaw, roll rates
var orientation = Quaternion()

func apply_deadzone(value: float, threshold: float = 0.05) -> float:
	if abs(value) < threshold:
		return 0.0
	return value
	
func apply_expo(input_value: float, expo: float) -> float:
	return (1.0 - expo) * input_value + expo * pow(input_value, 3)
	
func _physics_process(delta: float) -> void:
	var roll_input := Input.get_joy_axis(0, JOY_AXIS_LEFT_X) # roll
	var pitch_input := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y) # pitch
	var yaw_input := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) # yaw
	var throttle_input := Input.get_joy_axis(0, 4 as JoyAxis) # throttle

	angular_velocity.x = apply_deadzone(apply_expo(pitch_input, 0.4)) * MAX_ANGULAR_SPEED # pitch
	angular_velocity.z = apply_deadzone(apply_expo(roll_input, 0.4)) * MAX_ANGULAR_SPEED # roll
	angular_velocity.y = -apply_deadzone(apply_expo(yaw_input, 0.4)) * MAX_ANGULAR_SPEED # yaw

# Quaternion integration of rotation
	var local_pitch_axis = transform.basis.x.normalized()
	var local_roll_axis = transform.basis.z.normalized()
	var local_yaw_axis = transform.basis.y.normalized()

	# Quat
	var pitch_quat = Quaternion(local_pitch_axis, angular_velocity.x * delta)
	var roll_quat = Quaternion(local_roll_axis, angular_velocity.z * delta)
	var yaw_quat = Quaternion(local_yaw_axis, angular_velocity.y * delta)

	# Combine order matters (roll, pitch, yaw)
	var combined_q = roll_quat * pitch_quat * yaw_quat
	orientation =  combined_q * orientation
	orientation = orientation.normalized()

	transform.basis = Basis(orientation)

# Thrust
	thrust = clamp(throttle_input, 0, 1) * MAX_THRUST

	var up_dir = transform.basis.y.normalized()
	var thrust_force = up_dir * thrust

# Physics
	var gravity = Vector3.DOWN * ProjectSettings.get_setting("physics/3d/default_gravity")

	velocity += (gravity + thrust_force) * delta

	var drag_factor = 1.0 - DRAG * delta
	if drag_factor < 0.0:
		drag_factor = 0.0
	velocity.x *= drag_factor
	velocity.z *= drag_factor
	velocity.y *= drag_factor

# Update velocity property for CharacterBody3D and move
	self.velocity = velocity
	move_and_slide()
