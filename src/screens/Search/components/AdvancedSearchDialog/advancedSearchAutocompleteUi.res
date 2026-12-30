module Style = NativeStyle
module Profile = ProfileModeration

@module("#/state/preferences/ModerationOptions") @return(nullable)
external useModerationOpts: unit => option<Profile.options> = "useModerationOpts"

module Header = DmProfilePickerUi.Header
module Avatar = VerificationUi.CardAvatar

module NameAndHandle = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCardMain") external make: React.component<props> = "NameAndHandle"
}

@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external pXs: Style.t = "p_xs"
@get external padding: Style.t => float = "padding"
