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

--Applies the change and returns a receipt describing before and after
function myAction.execute(payload) end

--Reverses a receipt produced by execute
function myAction.undo(receipt) end

--Reapplies a receipt that was undone
function myAction.redo(receipt) end

return myAction
```

`execute` returns a receipt instead of relying on recomputation, so undo restores the exact prior state even when other changes happened in between. A batched operation, such as box selecting a hundred props, produces one receipt and therefore one undo step.

## Registration

Actions are registered by hand in `src/ReplicatedStorage/Registries/ActionRegistry.lua`:

```lua
local ActionRegistry = {
	["Selection"] = require(ReplicatedStorage.Actions.SelectionAction),
}
```

Only registered actions are available to use. The registry is a lookup table and holds no logic.

## Dispatch

`ActionController` owns dispatch, undo history, and validation. Gui, keybinds, and tools call the controller; they never require an action module directly. The controller is not built yet.

## Adding an action

1. Create `<Name>Action.lua` in this folder implementing the interface above
2. Register it in `ActionRegistry`
3. Add a row to the index in this file and in `.cursor/rules/actions.mdc`
