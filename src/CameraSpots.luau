-- WHERE THE CAMERAS ON THE CAR ARE, for each car: studs from the middle of its DriveSeat, right, up and back.
-- Measured from the surface of the models, because no two bonnets and roofs are as high:
-- Bonnet: 0.45 above the highest point of the bonnet, just before the windscreen. Bumper: 0.35 before the foremost point, 1.55 above
-- the road. Inside: the driver's eyes, 0.45 under the roof, 1.5 behind the steering wheel.
-- A new or changed model needs a new line. Its shape is in tests/shapes too, and the tests say when the two do not fit.
return {
	A110 = { Bonnet = Vector3.new(1.24, 3.77, -4.82), Bumper = Vector3.new(1.24, 1.68, -9.32), Inside = Vector3.new(0.00, 4.19, -0.08) },
	A4C = { Bonnet = Vector3.new(1.18, 3.57, -4.11), Bumper = Vector3.new(1.18, 1.75, -8.11), Inside = Vector3.new(0.00, 4.05, -0.08) },
	A90 = { Bonnet = Vector3.new(-1.41, 3.83, -4.41), Bumper = Vector3.new(-1.41, 1.47, -10.41), Inside = Vector3.new(0.00, 4.18, -0.06) },
	AE86 = { Bonnet = Vector3.new(-1.24, 3.48, -3.22), Bumper = Vector3.new(-1.24, 1.19, -8.32), Inside = Vector3.new(0.00, 3.82, -0.06) },
	C718 = { Bonnet = Vector3.new(1.26, 3.61, -4.28), Bumper = Vector3.new(1.26, 1.48, -9.18), Inside = Vector3.new(0.00, 4.00, -0.05) },
	DE5 = { Bonnet = Vector3.new(1.35, 3.22, -4.42), Bumper = Vector3.new(1.35, 0.99, -9.22), Inside = Vector3.new(0.00, 3.90, -0.08) },
	EK9 = { Bonnet = Vector3.new(-1.22, 3.16, -3.77), Bumper = Vector3.new(-1.22, 1.10, -8.57), Inside = Vector3.new(0.00, 3.75, -0.05) },
	EXS = { Bonnet = Vector3.new(-1.28, 3.68, -4.35), Bumper = Vector3.new(-1.28, 2.06, -8.45), Inside = Vector3.new(0.00, 4.01, -0.06) },
	FD3S = { Bonnet = Vector3.new(-1.37, 3.69, -4.18), Bumper = Vector3.new(-1.37, 1.72, -9.38), Inside = Vector3.new(0.00, 4.04, -0.06) },
	FK8 = { Bonnet = Vector3.new(1.38, 3.32, -4.42), Bumper = Vector3.new(1.38, 0.81, -9.02), Inside = Vector3.new(0.00, 3.84, -0.07) },
	GR86 = { Bonnet = Vector3.new(1.34, 3.55, -4.44), Bumper = Vector3.new(1.34, 1.53, -9.34), Inside = Vector3.new(0.00, 4.07, -0.06) },
	GT86 = { Bonnet = Vector3.new(-1.32, 3.55, -4.36), Bumper = Vector3.new(-1.32, 1.46, -9.36), Inside = Vector3.new(0.00, 4.06, -0.06) },
	GTR = { Bonnet = Vector3.new(1.67, 3.71, -4.54), Bumper = Vector3.new(1.67, 1.55, -10.94), Inside = Vector3.new(0.00, 4.08, -0.15) },
	R32 = { Bonnet = Vector3.new(-1.44, 3.52, -4.15), Bumper = Vector3.new(-1.44, 1.14, -9.55), Inside = Vector3.new(0.00, 3.94, -0.05) },
	RX8 = { Bonnet = Vector3.new(-1.37, 3.29, -4.01), Bumper = Vector3.new(-1.37, 1.18, -8.81), Inside = Vector3.new(0.00, 3.78, -0.06) },
	VB = { Bonnet = Vector3.new(1.39, 3.32, -4.41), Bumper = Vector3.new(1.39, 0.74, -9.01), Inside = Vector3.new(0.00, 3.78, -0.07) },
} :: { [string]: { [string]: Vector3 } }
