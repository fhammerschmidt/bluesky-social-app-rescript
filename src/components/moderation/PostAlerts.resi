type props = {
  post?: RescriptAtproto.PostView.t,
  modui: Bindings.ProfileModeration.ui,
  view?: [#expanded | #compact],
  includeMute?: bool,
  style?: Bindings.NativeStyle.t,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

let \"PostAlerts": React.component<props>
let make: React.component<props>
