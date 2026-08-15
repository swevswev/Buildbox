# Controllers

Controllers are where the actual logic lives. A controller owns one concern, holds the state for it, and exposes the functions everything else calls.

They live in `ReplicatedStorage` because a controller is either client only or shared between client and server. Server only and sensitive logic does not belong here; it lives in `ServerScriptService/Services/`.

## Index

| Controller | File | Handles | Runs on | Status |
|------------|------|---------|---------|--------|
| Action | `ActionController.lua` | Resolving an action by name, running it, logging its effects | Client | Dispatch only, no undo traversal |
| EditLog | `EditLogController.lua` | The undo history: add, remove, clear, get, setStatus | Client | Storage only, no inverters |
| TestCommand | `TestCommandController.lua` | Chat commands for firing actions by hand while developing | Client | In use |
| BoundaryDetection | `BoundaryDetectionController.lua` | Whether props sit inside a plot hitbox | Client and server | Not implemented |

## Registration

Controllers are registered by hand in `src/ReplicatedStorage/Registries/ControllerRegistry.lua`:

```lua
local ControllerRegistry = {
	["EditLog"] = ReplicatedStorage.Controllers.EditLogController,
}
```

Only registered controllers are available to use. Like every registry it is a lookup table and holds no logic.

It holds the ModuleScript rather than the required table, so controllers that depend on each other never form a require cycle through the registry.

## Client only or shared

A controller declares where it runs, and the split is not cosmetic. `BoundaryDetectionController` is the example: the geometry check is pure math and runs identically on both sides, but the part of the current `boundaryDetection.lua` that binds to `RenderStep` and recolors props green or red is client only and would error on the server.

Keep the two apart inside the controller. The shared half takes everything it needs as arguments and touches no `LocalPlayer`, no `RenderStep`, and no gui. The client half wraps it for live feedback.

Guard anything that cannot run on both sides with `RunService:IsClient()` rather than hoping it is never called.

## Controllers or Services

Everything in `ReplicatedStorage` is readable by the client, so a controller is never a trust boundary. An exploiter can read a shared controller and call its client half with whatever arguments they like.

A shared controller is for logic both sides need to agree on. The server still runs its own check through `Services` and its answer is the one that counts. The client copy exists so the player gets an instant answer, not so the server can skip the work.

| | Controllers | Services |
|---|---|---|
| Location | `ReplicatedStorage/Controllers` | `ServerScriptService/Services` |
| Visible to client | Yes | No |
| Holds authority | No | Yes |
| Examples | boundary detection, selection, modes | datastore writes, ownership checks, remote validation |

## Conventions

- One controller per concern. Name it `<Name>Controller.lua` in PascalCase.
- Requiring a controller does nothing. Work starts on `init`, so load order never decides behavior. Make `init` safe to call twice; a controller with no startup work simply has none.
- Because `ControllerRegistry` holds module references, a startup service can require each one and call `init` where it exists, without any controller registering itself.
- Controllers hold state. Registries and configs do not, which is what separates the three folders.
- A controller may require another controller, but never in a cycle. If two need each other, the shared part belongs in a third.
- Read tuning values from `Configs` through `observe` rather than taking them as constants.

## Where each folder fits

| Folder | Holds |
|--------|-------|
| `Actions` | Undoable commands, one receipt per operation |
| `Controllers` | Logic and state |
| `Registries` | Declarations fixed for the session |
| `Configs` | Values that change at runtime and signal on change |
| `ServerScriptService/Services` | Server authority and sensitive logic |

## Adding a controller

1. Create `<Name>Controller.lua` in this folder
2. Register it in `ControllerRegistry`
3. Split shared logic from client only logic if it runs on both sides
4. Add a row to the index in this file
