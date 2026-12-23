# BasicCarChassis

The driving part of RIJ (Racing in Japan): physics, tyres, engine, controls, cameras, dash, sounds and the live tuning panel. It knows nothing about roads, races or money. The game ([GameBrain](https://github.com/mount-fuji-roblox-racing/GameBrain)) uses the car; the car never uses the game.

## To change

| What | Where |
|---|---|
| how a car drives: weight, power, brakes, steering | `src/Cars/Coupe` |
| how it slides | `src/Tyre/TarmacTyre` |
| keys and buttons | `src/Input`, the list ACTIONS |
| phone buttons | `src/Touch` |
| cameras and speed feel | `src/CameraViews`, `src/Plugins/Cameras` |
| smoke, tyre marks, squeal | `src/Plugins/Tyres` |
| sounds | `src/SoundIds` (stand-ins, replace before release) |
| the tuning panel | `src/Tuning` |

A new car is a new file in `src/Cars` and a model, never a copied script.

## Rules

- `Sim` and `Tyre` never touch Roblox, so they can be tested without it.
- Every module in `Plugins` may look at the car but not change how it drives.
- The handling targets are tests. A bug fix starts with a test that fails.

## Test

From this folder, with [lune](https://github.com/lune-org/lune) 0.11:

- `lune run tests/run`: all tests, a few seconds
- `lune run tests/explore`: prints how the coupe handles, for tuning

## Where it comes from

Started from RRC's Brick-Chassis-Car, commit `7fbcb42` (22 Dec 2026), with the shape of ACBW's Tarmac Medium tyre. New here: tarmac tyre, drift help, steering limited to what the tyres can use, parking by itself, tuning panel. **Keep this repo private until RRC's other contributors have agreed.**
