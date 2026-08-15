--Types
export type EffectKind = "property" | "transform" | "existence" | "selection"

export type PropertyEffect =
{
	kind: "property",
	target: string,
	component: string?,
	property: string,
	before: any,
	after: any,
}

export type TransformState =
{
	cframe: CFrame?,
	--Vector3 on a part, number on a model, matching how each one is scaled
	size: (Vector3 | number)?,
}

export type TransformEffect =
{
	kind: "transform",
	target: string,
	before: TransformState,
	after: TransformState,
}

export type Presence = "present" | "absent"

export type ExistenceEffect =
{
	kind: "existence",
	target: string,
	before: Presence,
	after: Presence,
	--What the target needs to be rebuilt from nothing when reviving it is not an option
	spec: {[string]: any}?,
}

export type SelectionEffect =
{
	kind: "selection",
	added: {string},
	removed: {string},
}

export type Effect = PropertyEffect | TransformEffect | ExistenceEffect | SelectionEffect

--A local entry never leaves the client, pending is waiting on a server ack
export type EntryStatus = "local" | "pending" | "confirmed" | "rejected"

export type Entry =
{
	action: string,
	actionId: string,
	status: EntryStatus,
	timestamp: number,
	effects: {Effect},
}

--Only effect kinds registered here can be logged, and each one needs an inverse.
--An entry is refused unless every effect it carries is invertible, so an undo can never half apply
local EditLogTypeRegistry =
{
	["property"] = true,
	["transform"] = true,
	["existence"] = true,
	["selection"] = true,
}

return EditLogTypeRegistry
