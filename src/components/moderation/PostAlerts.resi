type props = {
  post?: RescriptAtproto.PostView.t,
  modui: ProfileModeration.ui,
  view?: [#expanded | #compact],
  includeMute?: bool,
  style?: NativeStyle.t,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

let \"PostAlerts": React.component<props>
let make: React.component<props>
