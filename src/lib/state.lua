local State = {
	Movement = {
		walkspeedEnabled = false,
		walkspeedValue = 16,
		jumpPowerEnabled = false,
		jumpPowerValue = 50,
		noClip = false,
	},
}

ESP = {
	enabled = false,
	boxes = false,
	boxStyle = "2D",
	skeleton = false,
	name = false,
	health = false,
	distance = false,
	teamCheck = false,
	textSize = 12,
	boxColor = Color3.fromRGB(255, 255, 255),
	skeletonColor = Color3.fromRGB(255, 255, 255),
	textColor = Color3.fromRGB(255, 255, 255),
},

return State
