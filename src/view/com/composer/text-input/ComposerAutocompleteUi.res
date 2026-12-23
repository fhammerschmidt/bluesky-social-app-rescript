module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Renderer = Bindings.TiptapRenderer
module Tippy = Bindings.Tippy

type atoms = {
  mt_sm: Style.t,
  border: Style.t,
  rounded_sm: Style.t,
  text_md: Style.t,
  px_sm: Style.t,
  py_md: Style.t,
  border_b: Style.t,
  flex_row: Style.t,
  gap_lg: Style.t,
  justify_between: Style.t,
  align_center: Style.t,
  gap_sm: Style.t,
  flex_1: Style.t,
  gap_xs: Style.t,
  font_semi_bold: Style.t,
  leading_snug: Style.t,
  text_right: Style.t,
  p_xs: Style.t,
  text_sm: Style.t,
  px_md: Style.t,
  py_sm: Style.t,
  gap_2xl: Style.t,
  rounded_xs: Style.t,
  transition_color: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@get external borderContrastHigh: Ui.themeAtoms => Style.t = "border_contrast_high"
type iosOnly = {ios: Style.t}
@module("#/alf") external platformIos: iosOnly => Style.t = "platform"
type queryResult = {data: Nullable.t<array<Profile.view>>, isFetching: bool}

@module("#/state/queries/actor-autocomplete")
external useActorAutocomplete: (string, bool) => queryResult = "useActorAutocompleteQuery"

let labeler = profile =>
  switch profile->Profile.associated {
  | Some(associated) => Bindings.JsValue.isTruthy(associated.labeler)
  | _ => false
  }

module UserAvatar = {
  type props = {avatar: Null.t<string>, size: float, @as("type") kind: [#labeler | #user]}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module PressableScale = {
  type props = {
    testID: string,
    style: Style.t,
    onPress: unit => unit,
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

module ProfileHeader = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Header"
}

module ProfileAvatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disabledPreview: bool}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module ProfileName = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

// Keep the full TipTap suggestion record and raw editor/ref identities. Only
// the properties actually read by the port are bound here.
type suggestion = dict<unknown>
type query = {query: string}
type autocomplete = query => promise<array<Profile.view>>
type autocompleteApi = {maybeClose: unit => bool}

@unboxed
type reactRef<'a> = Bindings.ReactRef.t<'a> =
  | Object(React.ref<Nullable.t<'a>>)
  | Callback(Nullable.t<'a> => option<unit => unit>)
  | @as(null) Null
  | @as(undefined) Undefined

@module("react")
external useImperativeHandle: (reactRef<'a>, unit => 'a) => unit = "useImperativeHandle"

@module("react") external useIndexState: float => (float, float => unit) = "useState"
type commandData = {id: string}
type keyEvent = {key: string}
type keyDown = {event: keyEvent}
type mentionApi = {onKeyDown: keyDown => bool}
@send external onKeyDown: (mentionApi, keyDown) => bool = "onKeyDown"
@get external items: suggestion => array<Profile.view> = "items"
@get external command: suggestion => commandData => unknown = "command"
@get external hide: suggestion => unit => unit = "hide"
@get external autocompleteRef: suggestion => reactRef<autocompleteApi> = "autocompleteRef"
@get external editor: suggestion => Renderer.editor = "editor"
@get external clientRect: suggestion => Nullable.t<Tippy.clientRect> = "clientRect"
@get external requiredClientRect: suggestion => Tippy.clientRect = "clientRect"
@get_index external at: (array<Profile.view>, float) => Nullable.t<Profile.view> = ""

type lifecycle = {
  onStart: suggestion => unit,
  onUpdate: suggestion => unit,
  onKeyDown: keyDown => bool,
  onExit: unit => unit,
}

type suggestionOptions = {items: autocomplete, render: unit => lifecycle}
type createOptions = {autocomplete: autocomplete, autocompleteRef: reactRef<autocompleteApi>}
