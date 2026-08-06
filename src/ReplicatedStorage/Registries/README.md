# Registries

Registries hold declarations that are fixed for the session. A registry is a lookup table: it is read, never written, and does not change while the game is running.

## Index

| Name | File | Holds | Status |
|------|------|-------|--------|
| ActionRegistry | `ActionRegistry.lua` | Which actions exist and where they live | In use |
| ControllerRegistry | `ControllerRegistry.lua` | Which controllers exist and where they live | Not implemented |

## Conventions

- A registry is data, not behavior. No dispatch, no state, no signals, no setters.
- Entries are declared by hand. Nothing is auto discovered, so anything not registered does not exist.
- Registry files are named `<Name>Registry.lua` in PascalCase.
- Read it directly: `require(ReplicatedStorage.Registries.ActionRegistry)`
- The logic that consumes a registry lives in a controller. `ActionController` dispatches; `ActionRegistry` only says what is registered.

## Registries or Configs

| | Registries | Configs |
|---|---|---|
| Changes at runtime | No | Yes |
| Notifies subscribers | No | Yes |
| Examples | max prop count, autosave interval, which actions exist | selection color, snap size, player settings |

If a player or gameplay can change the value, it belongs in `Configs`, not here.

`globalBuildingVals.lua` in `Modules` currently holds `MAXPROPS`, `MAXPROPSPREMIUM`, `AUTOSAVETIMER` and `MAXAUTOSAVES`. Those are registry values and belong in this folder.

## Adding a registry

1. Create `<Name>Registry.lua` returning a plain table
2. Add a row to the index in this file
3. Put any logic that uses it in a controller, not in the registry
