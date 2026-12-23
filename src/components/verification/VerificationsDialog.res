module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module V = VerificationUi
module View = Bindings.NativeView

type queryOptions = {did: string}
type query = {data: Nullable.t<Profile.view>, error: Nullable.t<unknown>}

@module("#/state/queries/profile")
external useProfileQuery: queryOptions => query = "useProfileQuery"

module VerificationRemovePrompt = {
  type props = {
    control: BadgeUi.dialogControl,
    profile: Profile.view,
    verifications: array<V.verification>,
    onConfirm: unit => unit,
  }

  @module("#/components/verification/VerificationRemovePrompt")
  external make: React.component<props> = "VerificationRemovePrompt"
}

type cardProps = {
  verification: V.verification,
  subject: Profile.view,
  outerDialogControl: BadgeUi.dialogControl,
}

let \"VerifierCard" = React.component((props: cardProps) => {
  let verification = props.verification
  let t = Ui.useTheme()
  let {translate, i18n} = Lingui.useLingui()
  let {?currentAccount} = BadgeUi.useSession()
  let moderationOpts = PostUi.useModerationOpts()
  let {data: profile, error} = useProfileQuery({did: verification.issuer})
  let verificationRemovePromptControl = BadgeUi.useDialogControl()
  let canAdminister =
    currentAccount->Option.map(account => verification.issuer == account.did)->Option.getOr(false)
  <View style={Style.Object(dict{"opacity": JsValue.toUnknown(verification.isValid ? 1.0 : 0.5)})}>
    <V.CardOuter>
      <V.CardHeader>
        {switch (error, profile, moderationOpts) {
        | (Nullable.Value(error), _, _) if JsValue.isTruthy(error) =>
          <>
            {React.jsx(V.CardAvatarPlaceholder.make, dict{})}
            <View style={Style.Array([Ui.flex1])}>
              <Ui.Text
                style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])} numberOfLines=1.0
              >
                {Lingui.trans(Lingui.msg({message: "Unknown verifier"}))}
              </Ui.Text>
              <Ui.Text
                emoji=true
                style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
                numberOfLines=1.0
              >
                {React.string(verification.issuer)}
              </Ui.Text>
            </View>
          </>
        | (_, Nullable.Value(profile), Nullable.Value(moderationOpts)) =>
          <>
            <V.CardLink
              profile
              style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, Ui.flex1])}
              onPress={() => props.outerDialogControl->BadgeUi.close}
            >
              <V.CardAvatar profile moderationOpts disabledPreview=true />
              <View style={Style.Array([Ui.flex1])}>
                <V.CardName profile moderationOpts />
                <Ui.Text
                  emoji=true
                  style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
                  numberOfLines=1.0
                >
                  {React.string(
                    i18n->V.dateLong(Date.fromString(verification.createdAt), {dateStyle: #long}),
                  )}
                </Ui.Text>
              </View>
            </V.CardLink>
            {canAdminister
              ? <View>
                  <V.Button
                    label={translate(Lingui.msg({message: "Remove verification"}))}
                    size=#small
                    variant=#outline
                    color=#negative
                    shape=#round
                    onPress={() => verificationRemovePromptControl->BadgeUi.openDialog}
                  >
                    <V.ButtonIcon icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} />
                  </V.Button>
                </View>
              : React.null}
          </>
        | _ =>
          <>
            {React.jsx(V.CardAvatarPlaceholder.make, dict{})}
            {React.jsx(V.CardNameAndHandlePlaceholder.make, dict{})}
          </>
        }}
      </V.CardHeader>
    </V.CardOuter>
    <VerificationRemovePrompt
      control=verificationRemovePromptControl
      profile={props.subject}
      verifications={[verification]}
      onConfirm={() => props.outerDialogControl->BadgeUi.close}
    />
  </View>
})

let \"Inner" = React.component((props: V.props) => {
  let state = props.verificationState
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let translate = Lingui.useLingui().translate
  let {gtMobile} = V.useBreakpoints()
  let userName = GetUserDisplayName.getUserDisplayName(props.profile)
  let label = state.profile.isViewer
    ? (
        state.profile.isVerified
          ? translate(Lingui.msg({message: "You are verified"}))
          : translate(Lingui.msg({message: "Your verifications"}))
      )
    : state.profile.isVerified
    ? translate(Lingui.msgTag`${Lingui.Text(userName)} is verified`)
    : translate(
        Lingui.msg({
          message: `${userName}'s verifications`,
          comment: "Possessive, meaning \"the verifications of {userName}\"",
        }),
      )
  <BadgeUi.DialogScrollableInner label style={V.scrollStyle(gtMobile)}>
    <View style={Style.Array([Ui.gapSm, Ui.pbLg])}>
      <Ui.Text style={V.titleStyle()}>{React.string(label)}</Ui.Text>
      <Ui.Text style={V.bodyStyle()}>
        {state.profile.isVerified
          ? Lingui.trans(
              Lingui.msg({
                message: "This account has a checkmark because it's been verified by trusted sources.",
              }),
            )
          : Lingui.trans(
              Lingui.msg({
                message: "This account has one or more attempted verifications, but it is not currently verified.",
              }),
            )}
      </Ui.Text>
    </View>
    {switch props.profile->V.verification {
    | Nullable.Value(data) =>
      <View style={Style.Array([Ui.pbXl, Ui.gapMd])}>
        <Ui.Text style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}>
          {Lingui.trans(Lingui.msg({message: "Verified by:"}))}
        </Ui.Text>
        <View style={Style.Array([Ui.gapLg])}>
          {data.verifications
          ->Array.map(verification =>
            React.jsxKeyed(
              \"VerifierCard",
              {verification, subject: props.profile, outerDialogControl: props.control},
              ~key=verification.uri,
              (),
            )
          )
          ->React.array}
        </View>
        {data.verifications->Array.some(v => !v.isValid) && state.profile.isViewer
          ? <V.Admonition kind=#warning style={Style.Array([Ui.mtXs])}>
              {Lingui.trans(Lingui.msg({message: "Some of your verifications are invalid."}))}
            </V.Admonition>
          : React.null}
      </View>
    | _ => React.null
    }}
    <View
      style={Style.Array([
        Ui.wFull,
        Ui.gapSm,
        Ui.justifyEnd,
        gtMobile
          ? Style.Array([Ui.flexRow, Ui.flexRowReverse, Ui.justifyStart])
          : Style.Array([Ui.flexCol]),
      ])}
    >
      <V.Button
        label={translate(Lingui.msg({message: "Close dialog"}))}
        size=#small
        variant=#solid
        color=#primary
        onPress={() => props.control->BadgeUi.close}
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</BadgeUi.ButtonText>
      </V.Button>
      <V.Link
        overridePresentation=true
        to=V.learnMoreUrl
        label={translate(
          Lingui.msg({
            message: "Learn more about verification on Bluesky",
            context: "english-only-resource",
          }),
        )}
        size=#small
        variant=#solid
        color=#secondary
        style={Style.Array([Ui.justifyCenter])}
        onPress={() =>
          ax->PostUi.metric(
            "verification:learn-more",
            dict{"location": JsValue.toUnknown("verificationsDialog")},
          )}
      >
        <BadgeUi.ButtonText>
          {Lingui.trans(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
        </BadgeUi.ButtonText>
      </V.Link>
    </View>
    {React.jsx(V.DialogClose.make, dict{})}
  </BadgeUi.DialogScrollableInner>
})

let \"VerificationsDialog" = React.component((props: V.props) =>
  <BadgeUi.DialogOuter control={props.control} nativeOptions={{preventExpansion: true}}>
    {React.jsx(V.DialogHandle.make, dict{})}
    {React.jsx(\"Inner", props)}
  </BadgeUi.DialogOuter>
)

let make = \"VerificationsDialog"
let useDialogControl = BadgeUi.useDialogControl
