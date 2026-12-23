module Profile = Bindings.ProfileModeration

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
type simpleProps = {profile?: Profile.view}
type fullProps = {profile: Profile.view}
type verification = {issuer: string}

type profileVerification = {
  verifiedStatus: string,
  trustedVerifierStatus: string,
  verifications: Nullable.t<array<verification>>,
}

@get external verification: Profile.view => Nullable.t<profileVerification> = "verification"
type prefs = {hideBadges: bool}
type preferences = {verificationPrefs: Nullable.t<prefs>}
type preferencesQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

@module("#/state/queries/useCurrentAccountProfile")
external useCurrentAccountProfile: unit => option<Profile.view> = "useCurrentAccountProfile"

@get external profileInput: simpleProps => Nullable.t<Profile.view> = "profile"

let useSimpleVerificationState = (props: simpleProps) => {
  let profile = profileInput(props)
  let preferences = usePreferencesQuery()
  let preferenceValue = switch preferences.data {
  | Nullable.Value(data) => data.verificationPrefs
  | _ => Nullable.undefined
  }
  let prefs = React.useMemo1(
    () => preferenceValue->Nullable.toOption->Option.getOr({hideBadges: false}),
    [preferenceValue],
  )
  React.useMemo2(() => {
    switch profile
    ->Nullable.toOption
    ->Option.flatMap(profile => profile->verification->Nullable.toOption) {
    | None => {role: #default, isVerified: false, showBadge: false}
    | Some(verification) =>
      let {verifiedStatus, trustedVerifierStatus} = verification
      let isVerifiedUser = verifiedStatus == "valid" || verifiedStatus == "invalid"
      let isVerifierUser = trustedVerifierStatus == "valid" || trustedVerifierStatus == "invalid"
      let isVerified =
        (isVerifiedUser && verifiedStatus == "valid") ||
          (isVerifierUser && trustedVerifierStatus == "valid")
      {
        role: isVerifierUser ? #verifier : #default,
        isVerified,
        showBadge: !prefs.hideBadges && isVerified,
      }
    }
  }, (profile, prefs))
}

let useFullVerificationState = (props: fullProps) => {
  let profile = props.profile
  let {?currentAccount} = BadgeUi.useSession()
  let currentAccountProfile = useCurrentAccountProfile()
  let profileState = useSimpleVerificationState({profile: profile})
  let viewerState = useSimpleVerificationState({profile: ?currentAccountProfile})
  React.useMemo4(() => {
    let verifications =
      profile
      ->verification
      ->Nullable.toOption
      ->Option.flatMap(v => v.verifications->Nullable.toOption)
      ->Option.getOr([])
    let wasVerified =
      profileState.role == #default && !profileState.isVerified && verifications->Array.length > 0
    let hasIssuedVerification =
      viewerState.role == #verifier &&
      profileState.role == #default &&
      verifications->Array.some(v =>
        currentAccount->Option.map(account => v.issuer == account.did)->Option.getOr(false)
      )
    {
      profile: {
        role: profileState.role,
        isVerified: profileState.isVerified,
        showBadge: profileState.showBadge,
        wasVerified,
        isViewer: currentAccount
        ->Option.map(account => Profile.did(profile) == account.did)
        ->Option.getOr(false),
      },
      viewer: viewerState.role == #verifier
        ? Verifier({isVerified: viewerState.isVerified, hasIssuedVerification})
        : Default({isVerified: viewerState.isVerified}),
    }
  }, (profile, currentAccount, profileState, viewerState))
}
