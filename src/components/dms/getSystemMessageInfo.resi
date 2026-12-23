type action = {
  kind: [#profile | #inviteLink],
  profile?: Bindings.ProfileModeration.view,
  displayName?: string,
}

type info = {@as("Icon") icon: TEMPLATE.icon, message: Bindings.Lingui.descriptor, action?: action}
type options = {short: bool}
type relatedProfiles = Map.t<string, Bindings.ProfileModeration.view>
let getSystemMessageInfo: (unknown, relatedProfiles, option<options>) => Null.t<info>
