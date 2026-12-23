module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Shared = AutocompleteInputShared
module Sift = Bindings.Sift

type query = {@as("type") kind: [#profile], query: string}
type results = {items: array<Shared.item>}
@module("#/components/Autocomplete") external useAutocomplete: query => results = "useAutocomplete"

module Autocomplete = {
  type props = {
    sift: Sift.t,
    data: array<Shared.item>,
    render: dict<unknown> => React.element,
    onSelect: Shared.item => unit,
    onDismiss: unit => unit,
  }

  @module("#/components/Autocomplete") external make: React.component<props> = "Autocomplete"
}

@module("#/components/Autocomplete")
external itemProfile: React.component<dict<unknown>> = "AutocompleteItemProfile"

@module("#/state/preferences/moderation-opts") @return(nullable)
external useModerationOpts: unit => option<Profile.options> = "useModerationOpts"

module Header = DmProfilePickerUi.Header
module Avatar = VerificationUi.CardAvatar

module NameAndHandle = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external pXs: Style.t = "p_xs"
@get external padding: Style.t => float = "padding"
