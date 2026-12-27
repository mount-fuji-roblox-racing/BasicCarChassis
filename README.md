# BasicCarChassis

The driving part of Midnight Touge Racing (MTR), and of RIJ (Racing in Japan) later: physics, tyres, engine, controls, cameras, dash, sounds and the live debug menu. It knows nothing about roads, races or money. The game ([GameBrain](https://github.com/mount-fuji-roblox-racing/GameBrain)) uses the car; the car never uses the game.

## To change

| What | Where |
|---|---|
| how all cars drive: springs, brakes, steering | `src/Cars/Coupe` (based on the Toyota GT86). The other cars are scaled from it |
| one car: weight, size, power, gears, driven wheels | its file in `src/Cars` |
| how well a car takes a gutter: 600, 100 or 50 % | `gutter` in its file; what the three mean: `GUTTER` in `src/CarSpecs` |
| traction control | `tame` in `src/Sim/Car`. The game sets `car.traction`, 0 to 1 |
| how a car is scaled from the coupe | `src/CarSpecs` |
| how it slides | `src/Tyre/TarmacTyre`, with the numbers of "Tarmac drift" in `src/Setups` over it |
| keys and buttons | `src/Input`, the list ACTIONS |
| phone buttons | `src/Touch` |
| the look of every screen | `src/Gui`; the round dial is `src/Gauge`, where it stands is at the top of `src/Plugins/Dash` |
| what moves in the interior: steering wheel, needles, gear knob | `src/Interior`, for your own car through `src/Plugins/Inside` |
| cameras and speed feel | `src/CameraViews`, `src/Plugins/Cameras`. What a player may set of them: `CameraViews.feel`. Bonnet, bumper and inside, for each car: `src/CameraSpots` |
| smoke, tyre marks, squeal | `src/Plugins/Tyres`. When a tyre leaves a mark: `src/Skid` |
| engine sounds of each car | `src/EngineSounds` |
| other sounds | `src/SoundIds` (stand-ins, replace before release) |
| the setup of the game, **"Tarmac drift"** | `src/Setups`. Developers save their own in the debug menu: `DebugMenu.saver` and `DebugMenu.setSaved`, the game keeps them. The action "next setup" switches |
| a setup for one car only | `own` in its file, as in `src/Cars/GTR`. It goes over "Tarmac drift" |
| the debug menu: what is in it. It has no key, the game calls `Input.press("debug menu")` from a button | `src/Tuning` |
| the debug menu: how it looks | `src/DebugMenu`. The game can add pages of buttons: `DebugMenu.pages` |
| the engine sounds of each car | `src/EngineSounds`: several recordings at different revs, blended by `src/Blend`. Listen to each one alone: page SOUNDS in the debug menu, `src/SoundTest` |

A new car is a new file in `src/Cars` and a model, never a copied script. The model is in GameAssets.

## Rules

- `Sim` and `Tyre` never touch Roblox, so they can be tested without it.
- Every module in `Plugins` may look at the car but not change how it drives.
- The handling targets are tests. A bug fix starts with a test that fails.

## Test

From this folder, with [lune](https://github.com/lune-org/lune) 0.11:

- `lune run tests/run`: all tests, a few seconds
- `lune run tests/explore`: prints how the coupe handles, for tuning. `lune run tests/explore 1` does it with "Tarmac drift"

## Where it comes from

Started from RRC's Brick-Chassis-Car, commit `7fbcb42` (22 Dec 2026), with the shape of ACBW's Tarmac Medium tyre. New here: tarmac tyre, drift help, steering limited to what the tyres can use, parking by itself, debug menu, setups. `GravelTyre` and `GravelTyreRwd` are BCC's own, to the newton. RRC's owner made RRC and owns this game too, and has cleared the reuse (22 Dec 2026).
