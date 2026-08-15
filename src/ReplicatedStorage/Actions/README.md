# Actions

Actions are the undoable commands of the build system. Each action is a ModuleScript in this folder that applies a change and can reverse it.

## Index

| Name | File | Handles | Status |
|------|------|---------|--------|
| Selection | `SelectionAction.lua` | select, deselect, toggle, clear | Not implemented |

## Interface

```lua
local myAction = {}

myAction.undoable = true

--Applies the change and returns the effects it produced
function myAction.execute(ctx, params) end

return myAction
```

An action does not implement its own undo. It reports **effects**, and each effect kind knows how to invert itself. The kinds and their types live in `Registries/EditLogTypeRegistry.lua`.

```lua
return {
	{kind = "existence", target = propId, before = "present", after = "absent"},
}
```

Effects record the exact before and after rather than relying on recomputation, so undo restores the prior state even when other changes happened in between. Returning several effects makes them one entry and therefore one undo step, which is how box selecting a hundred props stays a single press of undo.

Return nothing when the action changed nothing. `ActionController` wraps whatever comes back into a log entry, so actions never build entries, ids, or timestamps themselves.

## Registration

Actions are registered by hand in `src/ReplicatedStorage/Registries/ActionRegistry.lua`:

```lua
local ActionRegistry = {
	["Selection"] = ReplicatedStorage.Actions.SelectionAction,
}
```

Only registered actions are available to use. The registry is a lookup table and holds no logic.

The registry holds the ModuleScript, not the required table. `ActionController` requires it on dispatch and caches the result. Requiring here would load every action the moment the registry loads, so any action that reached back to the controller would form a require cycle.

## Dispatch

`ActionController` owns dispatch, undo history, and validation. Gui, keybinds, and tools call the controller; they never require an action module directly. The controller is not built yet.

## Adding an action

1. Create `<Name>Action.lua` in this folder implementing the interface above
2. Register it in `ActionRegistry`
3. Add a row to the index in this file and in `.cursor/rules/actions.mdc`
