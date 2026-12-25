# No Pets Allowed!

A small stealth comedy game for Roblox. Smuggle a duck past the night guard of Hotel Perchmore and deliver it to Room 207. The level and all characters are built from Roblox primitives and built-in materials.

## Prerequisites

- Windows with Roblox Studio (tested with 0.751.0.7511605)
- [Rokit](https://github.com/rojo-rbx/rokit) (tested with 1.2.0). `rokit.toml` pins Rojo 7.6.1.
- For live sync: the Rojo Studio plugin. Plugin 7.4.4 worked with Rojo 7.6.1 in our test. Matching versions are the safer choice.

Claude Code and the Studio MCP server are not needed to build or play the game.

## Build and play

Run these commands in this folder:

```powershell
rokit install
rojo build -o NoPetsAllowed.rbxlx
```

Open `NoPetsAllowed.rbxlx` in Studio and press Play.

`rokit install` is the documented way to fetch the pinned tools on a new computer. We did not run it, because Rojo 7.6.1 was already stored on the test computer.

## Develop with live sync

```powershell
rojo serve
```

1. Open a blank Baseplate place in Studio. Do not use a place that you want to keep unchanged.
2. Open the Rojo plugin and click **Connect** (localhost, port 34872).
3. Read the list of changes, then click **Accept**.
4. Edit files in `src/` and save. The scripts in the edit place update.
5. Press Play again to see the change. A running game keeps the old scripts.

## Controls

| Action | Keyboard | Gamepad | Touch |
|---|---|---|---|
| Walk, look, jump | Roblox defaults | Roblox defaults | Roblox defaults |
| Pick up, deliver, ring the bell | E | X | Tap the prompt |
| Calm the duck before it sneezes | F | Y | Tap the orange button |

Only the keyboard was tested.

## How to win

Take the duck near the entrance. The red carpet is the short, risky route. The corridor on the right is longer and has solid walls. Hide until the guard walks away. Calm the duck when it is about to sneeze, or the QUACK will attract the guard. The front desk bell sends the guard to the desk.

## Architecture

| Path | In Studio | Role |
|---|---|---|
| `src/shared/Config.luau` | ReplicatedStorage.Shared | All tuning values |
| `src/shared/Vision.luau` | ReplicatedStorage.Shared | Range, view angle and line-of-sight checks |
| `src/server/init.server.luau` | ServerScriptService.Server | Starts the game and connects prompts |
| `src/server/Hotel.luau`, `Build.luau` | ServerScriptService.Server | Build the level from parts |
| `src/server/DuckService.luau`, `DuckModel.luau` | ServerScriptService.Server | Ownership, distance checks, drop, delivery, score |
| `src/server/Sneeze.luau` | ServerScriptService.Server | Countdown, calm request, QUACK |
| `src/server/Guard.luau`, `GuardModel.luau`, `Walker.luau` | ServerScriptService.Server | Guard states, look and pathfinding |
| `src/client/` | StarterPlayerScripts.Client | HUD, calm input, guard limb animation |

The server decides who owns the duck, what the guard sees and who scores. It publishes the results as attributes. The client reads these attributes and sends one request, `CalmDuck`, which the server checks.

Guard states: Patrol, Investigate (heard a noise or lost sight), Chase and Return.

## Repeat the line-of-sight experiment

```powershell
rojo build experiment.project.json -o Experiment.rbxlx
```

1. Open `Experiment.rbxlx`, open the Output window and press Play.
2. Read the lines that start with `[Experiment]`. Condition A is distance and angle. Condition B adds a raycast.
3. To see one case again, switch to the server view and set the Workspace attribute `Case` to a number from 1 to 4.

The script uses `src/shared/Vision.luau`, the same module as the game. It is not part of the normal build.

## Run the two-client test

```powershell
rojo build multiplayer.project.json -o TwoClients.rbxlx
```

Open the file, choose a local server with 2 players in Studio's Test tab and start it. The server Output shows lines that start with `[Test]`. We started the same test with `StudioTestService:ExecuteMultiplayerTestAsync(2)`.

## Known limitations

- The guard looks at one point of the player, the centre of the body. A head that shows above low cover does not count.
- The guard only reacts to a player who carries the duck.
- There is one duck and one guard for all players on a server.
- The game has no sound effects. The QUACK is text.
- Scores are not saved.
- Walking speed is not verified by the server. Roblox Server Authority would be the next step against speed cheats.
- Use `CFrame`, not `Position`, for parts in the project file. `rojo build` 7.6.1 wrote `Position` values that Studio ignored when it opened the file.
