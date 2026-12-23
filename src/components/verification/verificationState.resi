type role = [#default | #verifier]
type simpleState = {role: role, isVerified: bool, showBadge: bool}

type profileState = {
  role: role,
  isVerified: bool,
  showBadge: bool,
  wasVerified: bool,
  isViewer: bool,
}

@tag("role")
type viewerState =
  | @as("default") Default({isVerified: bool})
  | @as("verifier") Verifier({isVerified: bool, hasIssuedVerification: bool})

type fullState = {profile: profileState, viewer: viewerState}
type simpleProps = {profile?: Bindings.ProfileModeration.view}
type fullProps = {profile: Bindings.ProfileModeration.view}
let useSimpleVerificationState: simpleProps => simpleState
let useFullVerificationState: fullProps => fullState
