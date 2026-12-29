module Ui = RescriptUi
module Style = NativeStyle
module Prompt = DraftUi.Prompt

type props = {control: BadgeUi.dialogControl, profile: ProfileModeration.view}
type safeLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

@react.componentWithProps
let make = ({control, profile}: props) => {
  let {translate} = Lingui.useLingui()
  let {gtMobile} = Ui.useBreakpoints()
  let moderationOpts = ModerationOptions.useModerationOpts()
  let {
    mutateAsync: create,
    isPending,
  } = UseVerificationCreateMutation.useVerificationCreateMutation()
  let (error, setError) = ReactState.useOptionalDataState(None)
  let onConfirm = React.useMemo4(() =>
    NativeControl.createAwaitGuard(
      _ => create({profile: profile}),
      () => {
        Ui.Toast.showDefault(React.string(translate(Lingui.msgTag`Successfully verified`)))
        BadgeUi.close(control)
      },
      reason => {
        setError(Some(translate(Lingui.msgTag`Verification failed, please try again.`)))
        logError("Failed to create a verification", {safeMessage: reason})
      },
    )
  , (translate, profile, create, control))
  <Prompt.Outer control>
    <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, Ui.pbSm])}>
      {React.jsx(SvgIconBrandsVerifiedCheck.\"VerifiedCheck", dict{"width": JsValue.toUnknown(18)})}
      <Prompt.Title style={Style.Array([Ui.pb0])}>
        {React.string(translate(Lingui.msgTag`Verify this account?`))}
      </Prompt.Title>
    </NativeView>
    <Prompt.Description>
      {React.string(translate(Lingui.msgTag`This action can be undone at any time.`))}
    </Prompt.Description>
    {switch moderationOpts {
    | Some(moderationOpts) =>
      <ProfileCardMain.HeaderView>
        <ProfileCardMain.AvatarView profile moderationOpts />
        <ProfileCardMain.NameAndHandleView profile moderationOpts />
      </ProfileCardMain.HeaderView>
    | None => React.null
    }}
    {switch error {
    | Some(error) =>
      <NativeView style={Style.Array([Ui.ptLg])}>
        <Admonition kind=#error>{React.string(error)}</Admonition>
      </NativeView>
    | None => ReactElements.falseNode
    }}
    <NativeView style={Style.Array([Ui.ptXl])}>
      {if JsValue.isTruthy(ProfileModeration.displayName(profile)) {
        <Prompt.Actions>
          <Button.Async
            variant=#solid
            color=#primary
            size={gtMobile ? #small : #large}
            label={translate(Lingui.msgTag`Verify account`)}
            onPress=onConfirm
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Verify account`))}</Button.Text>
            {isPending ? <Button.Icon icon=loaderIcon /> : ReactElements.falseNode}
          </Button.Async>
          <Prompt.Cancel />
        </Prompt.Actions>
      } else {
        <Admonition kind=#warning>
          {Lingui.trans(
            Lingui.msgTag`This user does not have a display name, and therefore cannot be verified.`,
          )}
        </Admonition>
      }}
    </NativeView>
    <Dialog.CloseView />
  </Prompt.Outer>
}

let \"VerificationCreatePrompt" = make
