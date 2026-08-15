# Configs

Configs hold values that can change while the game is running. Every key is declared with a default, and consumers subscribe to a key instead of reading it once, so a change reaches everything that uses it through one signal.

## Index

| File | Holds | Status |
|------|-------|--------|
| `EditLogConfig.lua` | `MaxEntries` | In use |
| `ConfigStore.lua` | `get`, `set`, `observe`, and the change signal | Not implemented |

Keys are declared per domain in `<Name>Config.lua`, not in one central file. Planned next: `SelectionConfig` for selection and hover colours, `GridConfig` for snap size.

## Declaring a key

```lua
--Config
local SelectionConfig =
{
	["Color"] = {default = Color3.fromRGB(0, 170, 255), setting = "Selection Color"},
	["HoverColor"] = {default = Color3.fromRGB(255, 200, 50)},
}

return SelectionConfig
```

The file is the group, so the keys above are addressed as `Selection.Color` and `Selection.HoverColor`.

A key with `setting` is player owned and persists. A key without one is session only and never reaches the datastore.

## Reading a key

```lua
local Config = require(ReplicatedStorage.Configs.ConfigStore)

--Fires immediately with the current value, then again on every change
Config.observe("Selection.Color", function(color)
	selectionBox.Color3 = color
end)
```

Do not read a config value into a local at load. That copy goes stale the moment the value changes, which is the problem this folder exists to solve.

Until `ConfigStore` exists there is nothing to observe, so a consumer reads the declared default directly, as `EditLogController` does with `EditLogConfig.MaxEntries.default`. Every one of those reads becomes an `observe` call when the store lands.

## Conventions

- Every runtime changeable value is declared here. No hardcoded colors, sizes, or tuning numbers in gui, tool, or action code.
- One write path. `Config.set` is the only way a value changes; settings ui and player data load both call it, and consumers only observe.
- `set` compares old against new and fires only the affected key, so an unchanged write is silent.
- Keys are `Group.Name`.
- Mode and tool state is not config. Whether Placement is active belongs to the build state, not here.

## Configs or Registries

| | Configs | Registries |
|---|---|---|
| Changes at runtime | Yes | No |
| Notifies subscribers | Yes | No |
| Examples | selection color, snap size, player settings | max prop count, which actions exist |

## Settings bridge

`ReplicatedStorage.Settings` carries `loadSettings` and `saveSetting`. Setting entries arrive as `{val, group, type, order}` keyed by setting name.

On load, every value maps onto the config key that declared it and is pushed through `Config.set`, so a data load and a player edit follow the same path and every observer updates the same way. Types that cannot be stored directly, such as `Color3`, are encoded at the settings boundary; Configs hold the real Roblox type locally.

## Adding a config key

1. Declare it in the config for its domain with a default, creating `<Name>Config.lua` if the domain has none
2. Add `setting` if a player can change it
3. Observe it where it is used rather than reading it once
4. Add it to the index in this file
