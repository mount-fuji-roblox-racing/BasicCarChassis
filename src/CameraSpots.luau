-- WHERE THE CAMERAS ON THE CAR ARE, for each car: studs from the middle of its DriveSeat, right, up and back.
-- Measured from the surface of the models, because no two bonnets and roofs are as high:
-- Bonnet: 0.45 above the highest point of the bonnet, just before the windscreen. Bumper: 0.35 before the foremost point, 1.55 above
-- the road. Inside: the driver's eyes, 0.65 under the roof, 1.05 behind the steering wheel: any higher or further back and the roof fills the picture.
-- In the R35, the FD3SK, the F488 and the AMV they are 0.52 under the roof: the steering wheel is high.
-- A new or changed model needs a new line. Its shape is in tests/shapes too, and the tests say when the two do not fit.
return {
	A110 = { Bonnet = Vector3.new(1.24, 3.77, -4.82), Bumper = Vector3.new(1.24, 1.68, -9.32), Inside = Vector3.new(0.00, 3.99, -0.53) },
	A4C = { Bonnet = Vector3.new(1.18, 3.57, -4.11), Bumper = Vector3.new(1.18, 1.75, -8.11), Inside = Vector3.new(0.00, 3.93, -0.53) },
	A90 = { Bonnet = Vector3.new(-1.41, 3.83, -4.41), Bumper = Vector3.new(-1.41, 1.47, -10.41), Inside = Vector3.new(0.00, 4.06, -0.51) },
	AE86 = { Bonnet = Vector3.new(-1.24, 3.48, -3.22), Bumper = Vector3.new(-1.24, 1.19, -8.32), Inside = Vector3.new(0.00, 3.62, -0.51) },
	C718 = { Bonnet = Vector3.new(1.26, 3.61, -4.28), Bumper = Vector3.new(1.26, 1.48, -9.18), Inside = Vector3.new(0.00, 3.80, -0.50) },
	DE5 = { Bonnet = Vector3.new(-1.35, 3.22, -4.42), Bumper = Vector3.new(-1.35, 0.99, -9.22), Inside = Vector3.new(0.00, 3.70, -0.53) },
	EK9 = { Bonnet = Vector3.new(-1.22, 3.16, -3.77), Bumper = Vector3.new(-1.22, 1.10, -8.57), Inside = Vector3.new(0.00, 3.55, -0.50) },
	EXS = { Bonnet = Vector3.new(-1.28, 3.68, -4.35), Bumper = Vector3.new(-1.28, 2.06, -8.45), Inside = Vector3.new(0.00, 3.89, -0.51) },
	FD3S = { Bonnet = Vector3.new(-1.37, 3.69, -4.18), Bumper = Vector3.new(-1.37, 1.72, -9.38), Inside = Vector3.new(0.00, 3.88, -0.51) },
	FK8 = { Bonnet = Vector3.new(-1.38, 3.32, -4.42), Bumper = Vector3.new(-1.38, 0.81, -9.02), Inside = Vector3.new(0.00, 3.64, -0.52) },
	GR86 = { Bonnet = Vector3.new(-1.34, 3.55, -4.44), Bumper = Vector3.new(-1.34, 1.53, -9.34), Inside = Vector3.new(0.00, 3.87, -0.51) },
	GT86 = { Bonnet = Vector3.new(-1.32, 3.55, -4.36), Bumper = Vector3.new(-1.32, 1.46, -9.36), Inside = Vector3.new(0.00, 3.86, -0.51) },
	GTR = { Bonnet = Vector3.new(1.67, 3.71, -4.54), Bumper = Vector3.new(1.67, 1.55, -10.94), Inside = Vector3.new(0.00, 3.96, -0.60) },
	R32 = { Bonnet = Vector3.new(-1.44, 3.52, -4.15), Bumper = Vector3.new(-1.44, 1.14, -9.55), Inside = Vector3.new(0.00, 3.82, -0.50) },
	RX8 = { Bonnet = Vector3.new(-1.37, 3.29, -4.01), Bumper = Vector3.new(-1.37, 1.18, -8.81), Inside = Vector3.new(0.00, 3.58, -0.51) },
	VB = { Bonnet = Vector3.new(-1.39, 3.32, -4.41), Bumper = Vector3.new(-1.39, 0.74, -9.01), Inside = Vector3.new(0.00, 3.58, -0.52) },
	EVO3 = { Bonnet = Vector3.new(-1.19, 3.27, -4.18), Bumper = Vector3.new(-1.19, 1.04, -8.38), Inside = Vector3.new(0.00, 3.74, -0.51) },
	EVO4 = { Bonnet = Vector3.new(-1.27, 3.34, -4.19), Bumper = Vector3.new(-1.27, 0.97, -8.69), Inside = Vector3.new(0.00, 3.83, -0.51) },
	R35 = { Bonnet = Vector3.new(-1.39, 3.74, -4.71), Bumper = Vector3.new(-1.39, 1.12, -10.01), Inside = Vector3.new(0.00, 4.12, -0.50) },
	GC8 = { Bonnet = Vector3.new(-1.29, 3.42, -4.47), Bumper = Vector3.new(-1.29, 1.04, -8.77), Inside = Vector3.new(0.00, 3.70, -0.51) },
	GC8B = { Bonnet = Vector3.new(-1.29, 3.42, -4.47), Bumper = Vector3.new(-1.29, 1.04, -8.77), Inside = Vector3.new(0.00, 3.70, -0.51) },
	AE86T = { Bonnet = Vector3.new(-1.26, 3.49, -3.41), Bumper = Vector3.new(-1.26, 1.34, -8.51), Inside = Vector3.new(0.00, 3.69, -0.35) },
	AE86K = { Bonnet = Vector3.new(-1.26, 3.49, -3.41), Bumper = Vector3.new(-1.26, 1.34, -8.51), Inside = Vector3.new(0.00, 3.69, -0.35) },
	FD3SK = { Bonnet = Vector3.new(-1.50, 3.52, -3.99), Bumper = Vector3.new(-1.50, 1.63, -9.29), Inside = Vector3.new(0.00, 3.80, -0.50) },
	FD3SB = { Bonnet = Vector3.new(-1.50, 3.52, -3.99), Bumper = Vector3.new(-1.50, 1.63, -9.29), Inside = Vector3.new(0.00, 3.80, -0.50) },
	S15 = { Bonnet = Vector3.new(-1.40, 3.35, -4.26), Bumper = Vector3.new(-1.40, 1.34, -9.26), Inside = Vector3.new(0.00, 3.65, -0.50) },
	S2K = { Bonnet = Vector3.new(-1.41, 3.35, -4.10), Bumper = Vector3.new(-1.41, 1.12, -9.80), Inside = Vector3.new(0.00, 3.82, -0.50) },
	R34C = { Bonnet = Vector3.new(-1.41, 3.40, -3.69), Bumper = Vector3.new(-1.41, 1.04, -9.29), Inside = Vector3.new(0.00, 3.62, -0.51) },
	R34Z = { Bonnet = Vector3.new(-1.36, 3.34, -4.27), Bumper = Vector3.new(-1.36, 1.12, -9.57), Inside = Vector3.new(0.00, 3.65, -0.51) },
	NSX = { Bonnet = Vector3.new(-1.34, 3.07, -5.28), Bumper = Vector3.new(-1.34, 1.23, -9.18), Inside = Vector3.new(0.00, 3.57, -0.52) },
	F488 = { Bonnet = Vector3.new(1.29, 3.11, -4.99), Bumper = Vector3.new(1.29, 1.31, -9.29), Inside = Vector3.new(0.00, 3.58, -0.52) },
	AMV = { Bonnet = Vector3.new(-1.43, 3.67, -4.99), Bumper = Vector3.new(-1.43, 1.38, -10.39), Inside = Vector3.new(0.00, 3.95, -0.53) },
} :: { [string]: { [string]: Vector3 } }
