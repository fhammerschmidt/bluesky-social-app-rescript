module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module State = VerificationState

let shouldShowVerificationCheckButton = (state: State.fullState) => {
  let hasIssued = switch state.viewer {
  | State.Verifier({hasIssuedVerification}) => hasIssuedVerification
  | State.Default(_) => false
  }
  let ok = switch state.profile.role {
  | #default =>
    state.profile.isVerified || state.profile.isViewer && state.profile.wasVerified || hasIssued
  | #verifier => state.profile.isViewer || state.profile.isVerified
  }
  ok && (state.profile.showBadge || state.profile.isViewer || hasIssued)
}

type props = {profile: Profile.view, width: float, hitSlop: Ui.hitSlop}

type badgeProps = {
  profile: Profile.view,
  width: float,
  hitSlop: Ui.hitSlop,
  verificationState: State.fullState,
}

module VerificationsDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    profile: Profile.view,
    verificationState: State.fullState,
  }

  @module("#/components/verification/VerificationsDialog")
  external make: React.component<props> = "VerificationsDialog"
}

module VerifierDialog = {
  @module("#/components/verification/VerifierDialog")
  external make: React.component<VerificationsDialog.props> = "VerifierDialog"
}

let \"Badge" = React.component((props: badgeProps) => {
  let state = props.verificationState
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let verificationsDialogControl = BadgeUi.useDialogControl()
  let verifierDialogControl = BadgeUi.useDialogControl()
  let verifiedByHidden = !state.profile.showBadge && state.profile.isViewer
  <>
    <BadgeUi.RenderBadgeButton
      label={state.profile.isViewer
        ? l(Lingui.msg({message: "View your verifications"}))
        : l(Lingui.msg({message: "View this user's verifications"}))}
      hitSlop={props.hitSlop}
      onPress={evt => {
        evt->BadgeUi.preventDefault
        ax->PostUi.metric("verification:badge:click", dict{})
        if state.profile.role == #verifier {
          verifierDialogControl->BadgeUi.openDialog
        } else {
          verificationsDialogControl->BadgeUi.openDialog
        }
      }}
    >
      {interaction =>
        <Bindings.NativeView
          style={Style.Array([
            Ui.justifyEnd,
            Ui.alignEnd,
            Ui.transitionTransform,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(props.width),
                "height": JsValue.toUnknown(props.width),
                "transform": JsValue.toUnknown([{"scale": interaction.hovered ? 1.1 : 1.0}]),
              },
            ),
          ])}
        >
          {React.jsx(
            VerificationCheck.make,
            dict{
              "width": JsValue.toUnknown(props.width),
              "fill": JsValue.toUnknown(
                verifiedByHidden
                  ? t.atoms.bg_contrast_100->Ui.backgroundColor
                  : state.profile.isVerified
                  ? t.palette.primary_500
                  : t.atoms.bg_contrast_100->Ui.backgroundColor,
              ),
              "verifier": JsValue.toUnknown(state.profile.role == #verifier),
            },
          )}
        </Bindings.NativeView>}
    </BadgeUi.RenderBadgeButton>
    <VerificationsDialog
      control=verificationsDialogControl profile={props.profile} verificationState=state
    />
    <VerifierDialog control=verifierDialogControl profile={props.profile} verificationState=state />
  </>
})

let \"VerificationCheckButton" = React.component((props: props) => {
  let state = State.useFullVerificationState({profile: props.profile})
  shouldShowVerificationCheckButton(state)
    ? React.jsx(
        \"Badge",
        {
          profile: props.profile,
          verificationState: state,
          width: props.width,
          hitSlop: props.hitSlop,
        },
      )
    : React.null
})

let make = \"VerificationCheckButton"
