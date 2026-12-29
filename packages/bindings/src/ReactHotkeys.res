type scopes = {enableScope: string => unit, disableScope: string => unit}
type options = {scopes: array<string>, description: string, preventDefault?: bool, useKey?: bool}
type registration

module Provider = {
  type props = {initiallyActiveScopes: array<string>, children: React.element}
  @module("react-hotkeys-hook") external make: React.component<props> = "HotkeysProvider"
}

@module("react-hotkeys-hook") external useHotkeysContext: unit => scopes = "useHotkeysContext"

@module("react-hotkeys-hook")
external useHotkeys: (string, unit => unit, options) => registration = "useHotkeys"

@module("react-hotkeys-hook")
external useHotkeysWithDeps: (string, unit => unit, options, array<'a>) => registration =
  "useHotkeys"
