module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Status = DmStatusUi
module Lingui = Bindings.Lingui
module ButtonText = BadgeUi.ButtonText
module Actions = DmMessageActionUi

type props = {shape?: [#pill | #banner], style?: Style.t}

let \"DialogInner" = (_props: dict<unknown>) => {
  let l = Lingui.useLingui().translate
  let control = AfterReportUi.useDialogContext()
  let (details, setDetails) = DmReactionUi.useStringState("")
  let {gtMobile} = AfterReportUi.useBreakpoints()
  let client = Status.useFirstPartyProxyClient()
  let {currentAccount} = DmEmojiUi.useSession()
  let {mutate, isPending} = Status.useAppealMutation({
    mutationFn: async () => {
      let account = switch currentAccount {
      | Nullable.Value(account) => account
      | _ => JsError.throwWithMessage("No current account, should be unreachable")
      }
      let _ = await client->Status.submitAppeal(
        Status.appealMethod,
        {subject: {tag: #"com.atproto.admin.defs#repoRef", did: account.did}, reason: details},
        {service: Status.modProxyService},
      )
    },
    onError: err => {
      Status.logError("Failed to submit chat appeal", {message: err})
      Actions.toastWithOptions(
        l(Lingui.msg({message: "Failed to submit appeal, please try again."})),
        {kind: #error},
      )
    },
    onSuccess: () => {
      control->BadgeUi.close
      Actions.toast(l(Lingui.msg({message: "Appeal submitted", context: "toast"})))
    },
  })
  let onSubmit = React.useCallback1(() => mutate(), [mutate])
  let onBack = React.useCallback1(() => control->BadgeUi.close, [control])
  <Status.DialogScrollable label={l(Lingui.msg({message: "Appeal this decision"}))}>
    <Ui.Text style={Style.Array([Ui.text2xl, Ui.fontSemiBold, Ui.pbXs, Ui.leadingTight])}>
      {Lingui.trans(Lingui.msg({message: "Appeal this decision"}))}
    </Ui.Text>
    <Ui.Text style={Style.Array([Ui.textMd, Ui.leadingSnug])}>
      {Lingui.trans(
        Lingui.msg({message: "This appeal will be sent to Bluesky's moderation service."}),
      )}
    </Ui.Text>
    <View style={Style.Array([Status.myMd])}>
      <Status.DialogInput
        label={l(Lingui.msg({message: "Text input field"}))}
        placeholder={l(
          Lingui.msg({
            message: "Please explain why you think your chats were incorrectly disabled",
          }),
        )}
        value=details
        onChangeText=setDetails
        autoFocus=true
        numberOfLines=3.0
        multiline=true
        maxLength=300.0
      />
    </View>
    <View
      style={Style.Array(
        gtMobile ? [Ui.flexRow, DmEmojiUi.justifyBetween] : [Status.flexColReverse, Ui.gapSm],
      )}
    >
      <Status.AppealButton
        testID="backBtn"
        variant=#solid
        color=#secondary
        size=#large
        onPress=onBack
        label={l(Lingui.msg({message: "Back"}))}
      >
        <ButtonText>{Lingui.trans(Lingui.msg({message: "Back"}))}</ButtonText>
      </Status.AppealButton>
      <Status.AppealButton
        testID="submitBtn"
        variant=#solid
        color=#primary
        size=#large
        onPress=onSubmit
        label={l(Lingui.msg({message: "Submit"}))}
      >
        <ButtonText>{Lingui.trans(Lingui.msg({message: "Submit"}))}</ButtonText>
        {isPending ? <Status.PendingIcon icon=Status.loaderIcon /> : React.null}
      </Status.AppealButton>
    </View>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </Status.DialogScrollable>
}

let \"DialogInner" = React.component(\"DialogInner")

let \"AppealDialog" = (_props: dict<unknown>) => {
  let control = BadgeUi.useDialogControl()
  let l = Lingui.useLingui().translate
  <>
    <Status.AppealButton
      testID="appealDisabledChatBtn"
      color=#secondary_inverted
      size=#large
      onPress={control->ConvoUi.openControl}
      label={l(Lingui.msg({message: "Appeal this decision"}))}
      style={Style.Array([Status.mtLg, Ui.wFull])}
    >
      <ButtonText>{Lingui.trans(Lingui.msg({message: "Appeal this decision"}))}</ButtonText>
    </Status.AppealButton>
    <Status.DialogOuter control>
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      {React.jsx(\"DialogInner", dict{})}
    </Status.DialogOuter>
  </>
}

let \"AppealDialog" = React.component(\"AppealDialog")

let \"ChatDisabled" = (props: props) => {
  let t = Ui.useTheme()
  let pill = props.shape->Option.getOr(#pill) === #pill
  <View
    style={Style.Array([pill ? Ui.pMd : Style.False, props.style->Option.getOr(Style.Undefined)])}
  >
    <View
      style={Style.Array([
        Ui.alignCenter,
        Ui.justifyCenter,
        Status.pLg,
        Style.Object(t.atoms->Status.bgContrast50),
        pill ? Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(40.0)}) : Style.False,
      ])}
    >
      {React.jsx(
        SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
        dict{
          "fill": JsValue.toUnknown(t.atoms.text->Ui.color),
          "size": JsValue.toUnknown("lg"),
          "style": JsValue.toUnknown(Style.Array([DmEmojiUi.mbXs])),
        },
      )}
      <Ui.Text
        style={Style.Array([
          DmEmojiUi.mbXs,
          Ui.textCenter,
          Ui.textMd,
          Ui.fontSemiBold,
          Style.Object(t.atoms.text),
        ])}
      >
        {Lingui.trans(Lingui.msg({message: "Your chats have been disabled"}))}
      </Ui.Text>
      <Ui.Text
        style={Style.Array([
          Ui.textCenter,
          Ui.textSm,
          Ui.leadingSnug,
          Style.Object(t.atoms.text_contrast_high),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({
            message: "Our moderators have reviewed reports and decided to disable your access to chats on Bluesky.",
          }),
        )}
      </Ui.Text>
      {React.jsx(\"AppealDialog", dict{})}
    </View>
  </View>
}

let \"ChatDisabled" = React.component(\"ChatDisabled")
