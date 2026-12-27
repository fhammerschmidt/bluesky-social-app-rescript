let parseAgeAssuranceRedirectDialogState = AgeAssuranceRedirectCore.parseState

let useAgeAssuranceRedirectDialogControl = () =>
  AgeAssuranceRedirectUi.useGlobalDialogsControl().ageAssuranceRedirectDialogControl

module RedirectInner = {
  @react.component
  let make = (~optimisticState: option<AgeAssuranceRedirectCore.state>=?) => {
    ignore(optimisticState)
    let control = useAgeAssuranceRedirectDialogControl()
    let phase = AgeAssuranceRedirectCore.usePolling(Some(control))
    <AgeAssuranceRedirectContent
      surface=Dialog phase onClose={() => BadgeUi.close(control.control)}
    />
  }
}

@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let control = useAgeAssuranceRedirectDialogControl()
  <AgeAssuranceDialogUi.Outer control={control.control} onClose={() => control.clear()}>
    <ModerationDialogUi.Handle />
    <ModerationDialogUi.ScrollableInner
      label={translate(Lingui.msgTag`Verifying your age assurance status`)}
      style={NativeStyle.Array([
        RescriptUi.web(NativeStyle.Object(dict{"maxWidth": JsValue.toUnknown(400)})),
      ])}
    >
      <RedirectInner optimisticState=?control.value />
    </ModerationDialogUi.ScrollableInner>
  </AgeAssuranceDialogUi.Outer>
}

let \"Inner" = RedirectInner.make
let \"AgeAssuranceRedirectDialog" = make
