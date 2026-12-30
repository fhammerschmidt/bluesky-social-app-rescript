let usePromptControl = Dialog.useDialogControl

type props = {
  control: BadgeUi.dialogControl,
  profile: ProfileModeration.view,
  verifications: array<ProfileModeration.verificationEntry>,
  onConfirm?: unit => unit,
}

type safeLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"

@react.componentWithProps
let make = ({control, profile, verifications, onConfirm: ?onConfirmInner}: props) => {
  let {translate} = Lingui.useLingui()
  let {mutateAsync: remove} = UseVerificationsRemoveMutation.useVerificationsRemoveMutation()
  let onConfirm = React.useMemo5(() =>
    NativeControl.createPreparedAwaitRecovery(
      _ => onConfirmInner->Option.forEach(f => f()),
      _ => None,
      (_, _) => (),
      _ => remove({profile, verifications}),
      (_, _) =>
        RescriptUi.Toast.showDefault(React.string(translate(Lingui.msgTag`Removed verification`))),
      (_, reason) => {
        RescriptUi.Toast.showText(
          translate(Lingui.msgTag`Failed to remove verification`),
          {kind: #error},
        )
        logError("Failed to remove verification", {safeMessage: reason})
      },
    )
  , (translate, profile, verifications, remove, onConfirmInner))
  <DraftUi.Prompt.BasicAsync
    control
    title={translate(Lingui.msgTag`Remove your verification for this account?`)}
    onConfirm
    confirmButtonCta={translate(Lingui.msgTag`Remove verification`)}
    confirmButtonColor=#negative
  />
}

let \"VerificationRemovePrompt" = make
