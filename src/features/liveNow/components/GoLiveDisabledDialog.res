module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {control: BadgeUi.dialogControl, status: LiveDialogUi.appealStatus}

let dialogInner = (props: props) => {
  let {translate: l} = Lingui.useLingui()
  let client = LiveDialogUi.useFirstPartyProxyClient()
  let (details, setDetails) = Bindings.ReactState.useStringState("")
  let {mutate, isPending} = Bindings.ReactQuery.useAsyncAction({
    mutationFn: async () => {
      if !Bindings.JsValue.isTruthy(client->LiveDialogUi.clientDid) {
        JsError.throwWithMessage("Not logged in")
      }
      let uri = switch props.status.uri {
      | Nullable.Value(uri) if uri !== "" => uri
      | _ => JsError.throwWithMessage("Status is missing uri or cid")
      }
      let cid = switch props.status.cid {
      | Nullable.Value(cid) if cid !== "" => cid
      | _ => JsError.throwWithMessage("Status is missing uri or cid")
      }
      if LiveDialogUi.dev {
        LiveDialogUi.logAppeal("Submitting go live appeal", {details: details})
      } else {
        let _ = await client->RescriptAtproto.Client.callWithService(
          LiveDialogUi.appealMethod,
          {subject: {tag: #"com.atproto.repo.strongRef", uri, cid}, reason: details},
          {service: LiveDialogUi.modProxyService},
        )
      }
    },
    onError: () =>
      DmMessageActionUi.toastWithOptions(
        l(Lingui.msgTag`Failed to submit appeal, please try again.`),
        {kind: #error},
      ),
    onSuccess: () => {
      props.control->BadgeUi.close
      DmMessageActionUi.toastWithOptions(
        l(Lingui.msg({message: "Appeal submitted", context: "toast"})),
        {kind: #success},
      )
    },
  })
  let onSubmit = React.useCallback1(() => mutate(), [mutate])
  <BadgeUi.DialogScrollableInner
    label={l(Lingui.msgTag`Appeal livestream suspension`)}
    style={Style.Array([
      RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400.)})),
    ])}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapLg])}>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.text2xl,
            RescriptUi.fontSemiBold,
            RescriptUi.leadingSnug,
            RescriptUi.pr4xl,
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Going live is currently disabled for your account`)}
        </RescriptUi.Text>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
          {Lingui.trans(
            Lingui.msgTag`You are currently blocked from using the Go Live feature. To appeal this moderation decision, please submit the form below.`,
          )}
        </RescriptUi.Text>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
          {Lingui.trans(Lingui.msgTag`This appeal will be sent to Bluesky's moderation service.`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
        <DmStatusUi.DialogInput
          label={l(Lingui.msgTag`Text input field`)}
          placeholder={l(
            Lingui.msgTag`Please explain why you think your Go Live access was incorrectly disabled.`,
          )}
          value=details
          onChangeText=setDetails
          autoFocus=true
          numberOfLines=3.
          multiline=true
          maxLength=300.
        />
        <LiveDialogUi.AppealButton
          testID="submitBtn"
          variant=#solid
          color=#primary
          size=#large
          onPress=onSubmit
          label={l(Lingui.msgTag`Submit`)}
        >
          <BadgeUi.ButtonText>{React.string(l(Lingui.msgTag`Submit`))}</BadgeUi.ButtonText>
          {isPending
            ? <LanguagePickerUi.ButtonIcon icon=SettingsUtilityUi.loaderIcon />
            : React.null}
        </LiveDialogUi.AppealButton>
      </Bindings.NativeView>
    </Bindings.NativeView>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
}

let \"DialogInner" = React.component(dialogInner)

let \"GoLiveDisabledDialog" = ({control, status}: props) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {React.jsx(\"DialogInner", {control, status})}
  </BadgeUi.DialogOuter>

let make = React.component(\"GoLiveDisabledDialog")
let \"GoLiveDisabledDialog" = make
