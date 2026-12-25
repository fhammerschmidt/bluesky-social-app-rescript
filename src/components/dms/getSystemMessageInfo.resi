type action = {
  kind: [#profile | #inviteLink],
  profile?: ProfileModeration.view,
  displayName?: string,
}

type info = {@as("Icon") icon: TEMPLATE.icon, message: Lingui.descriptor, action?: action}
type options = {short: bool}
type relatedProfiles = Map.t<string, ProfileModeration.view>
let getSystemMessageInfo: (unknown, relatedProfiles, option<options>) => Null.t<info>
