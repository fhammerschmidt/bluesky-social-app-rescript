module Style = NativeStyle

type feedViewPreferences = {
  hideReplies: Nullable.t<bool>,
  hideReposts: Nullable.t<bool>,
  hideQuotePosts: Nullable.t<bool>,
  lab_mergeFeedEnabled: Nullable.t<bool>,
}

type preferences = {feedViewPrefs: Nullable.t<feedViewPreferences>}
type preferencesQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

type feedViewUpdate = {
  hideReplies?: bool,
  hideReposts?: bool,
  hideQuotePosts?: bool,
  lab_mergeFeedEnabled?: bool,
}

type feedMutation = {mutate: feedViewUpdate => unit, variables: Nullable.t<feedViewPreferences>}

@module("#/state/queries/preferences")
external useSetFeedViewPreferencesMutation: unit => feedMutation =
  "useSetFeedViewPreferencesMutation"

module Tip = {
  type props = {@as("type") kind: [#tip | #info], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module ThreadRadioItem = {
  type props = {name: string, label: string, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

// The known labels object is defined in EmbedPlayer; Object.entries maintains insertion order.
@val @scope("Object")
external labelEntries: EmbedPlayer.labels => array<(EmbedPlayer.source, string)> = "entries"

@module("#/alf") external nativeElement: React.element => React.element = "native"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
@module("#/alf") @scope("atoms") external my0: Style.t = "my_0"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"

module ThreadRadioLabel = {
  @module("#/components/forms/Toggle")
  external make: React.component<SettingsScreenUi.childrenProps> = "LabelText"
}
