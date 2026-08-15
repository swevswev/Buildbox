# Registries

Registries hold declarations that are fixed for the session. A registry is a lookup table: it is read, never written, and does not change while the game is running.

## Index

| Name | File | Holds | Status |
|------|------|-------|--------|
| ActionRegistry | `ActionRegistry.lua` | Which actions exist and where they live | In use |
| ControllerRegistry | `ControllerRegistry.lua` | Which controllers exist and where they live | In use |
| EditLogTypeRegistry | `EditLogTypeRegistry.lua` | The effect and entry types, and which effect kinds can be inverted | In use |

## Conventions

- A registry is data, not behavior. No dispatch, no state, no signals, no setters.
- A registry may also export the types for what it registers, as `EditLogTypeRegistry` does, so a kind and its type stay in one file.
- A registry of modules holds the ModuleScript, not `require(...)`. Whoever consumes it requires on use and caches, which keeps the registered module free to depend on its consumer.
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
