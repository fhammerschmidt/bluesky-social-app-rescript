module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module DialogUi = ModerationDialogUi
module Client = RescriptAtproto.Client
module JsValue = Bindings.JsValue

type props = {label: UseLabelInfo.label, control: BadgeUi.dialogControl, onPressBack: unit => unit}

@module("#/state/session")
external useLabelerProxyClient: string => Client.t = "useLabelerProxyClient"

@tag("$type")
type subject =
  | @as("com.atproto.admin.defs#repoRef") RepoRef({did: option<string>})
  | @as("com.atproto.repo.strongRef") StrongRef({uri: option<string>, cid: option<string>})

type action = {@as("$type") tag: [#"tools.ozone.inbox.appealActionedSubject#labelRef"], val: string}
type params = {action: action, subject: subject, reason: string}

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appealMethod: Client.method<params, unknown> = "appealActionedSubject"

@module("#/lib/xrpc-error")
external matchError: (unknown, Client.method<params, unknown>) => option<[#AlreadyAppealed]> =
  "matchXrpcError"

@module("#/logger") @scope("logger")
external logError: (string, {"message": unknown}) => unit = "error"

@module("#/env") external isAndroid: bool = "IS_ANDROID"

let \"AppealForm" = React.component(({label, control, onPressBack}: props) => {
  let {translate} = Lingui.useLingui()
  let {labeler, strings} = UseLabelInfo.useLabelInfo(label)
  let {gtMobile} = DialogUi.useBreakpoints()
  let (details, setDetails) = Bindings.ReactState.useStringState("")
  let {subject} = Moderation.useLabelSubject({label: label})
  let isAccountReport = Bindings.JsObject.hasProperty(subject, "did")
  let client = useLabelerProxyClient(label.src)
  let sourceName = DialogUi.sourceName(label, labeler)
  let (error, setError) = Bindings.ReactState.useNullStringState(Null.null)
  let {mutate, isPending} = Bindings.ReactQuery.useMutationCallbacks({
    mutationFn: async () => {
      let _ = await Client.callWithService(
        client,
        appealMethod,
        {
          action: {tag: #"tools.ozone.inbox.appealActionedSubject#labelRef", val: label.val},
          subject: isAccountReport
            ? RepoRef({did: subject.did})
            : StrongRef({uri: subject.uri, cid: subject.cid}),
          reason: details,
        },
        {service: `${label.src}#atproto_labeler`},
      )
    },
    onError: err => {
      setError(
        Null.Value(
          matchError(err, appealMethod) === Some(#AlreadyAppealed)
            ? translate(
                Lingui.msgTag`You've already appealed this label and it's being reviewed by our moderation team.`,
              )
            : translate(Lingui.msgTag`Failed to submit appeal, please try again.`),
        ),
      )
      logError("Failed to submit label appeal", {"message": err})
    },
    onSuccess: () => {
      BadgeUi.close(control)
      RescriptUi.Toast.showDefault(
        React.string(translate(Lingui.msg({message: "Appeal submitted", context: "toast"}))),
      )
    },
  })
  <>
    <Bindings.NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.text2xl,
          RescriptUi.fontSemiBold,
          RescriptUi.pbXs,
          RescriptUi.leadingTight,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Appeal "${Lingui.Text(strings.name)}" label`)}
      </RescriptUi.Text>
      <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`This appeal will be sent to <0>${Lingui.Text(
              sourceName,
            )}</0>.`,
          }),
          dict{
            "0": <DialogUi.InlineLinkText
              label=sourceName
              to={DialogUi.makeProfileLink(DialogUi.sourceProfile(label, labeler))}
              onPress={() => BadgeUi.close(control)}
              style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
            />,
          },
        )}
      </RescriptUi.Text>
    </Bindings.NativeView>
    {switch error {
    | Null.Value(error) if JsValue.isTruthy(error) =>
      <DialogUi.Admonition kind=#error style={Style.Array([RescriptUi.mtSm])}>
        {React.string(error)}
      </DialogUi.Admonition>
    | _ => React.null
    }}
    <Bindings.NativeView style={Style.Array([DialogUi.myMd])}>
      <DialogUi.Input
        label={translate(Lingui.msgTag`Text input field`)}
        placeholder={translate(
          Lingui.msgTag`Please explain why you think this label was incorrectly applied by ${Lingui.Text(
            DialogUi.sourceName(label, labeler),
          )}`,
        )}
        value=details
        onChangeText=setDetails
        autoFocus=true
        numberOfLines=3.0
        multiline=true
        maxLength=300.0
      />
    </Bindings.NativeView>
    <Bindings.NativeView
      style={gtMobile
        ? Style.Array([RescriptUi.flexRow, RescriptUi.justifyBetween])
        : Style.Array([
            Style.Object(dict{"flexDirection": JsValue.toUnknown("column-reverse")}),
            RescriptUi.gapSm,
          ])}
    >
      <DialogUi.Button
        testID="backBtn"
        variant=#solid
        color=#secondary
        size=#large
        onPress=onPressBack
        label={translate(Lingui.msgTag`Back`)}
      >
        <DialogUi.ButtonText>{React.string(translate(Lingui.msgTag`Back`))}</DialogUi.ButtonText>
      </DialogUi.Button>
      <DialogUi.Button
        testID="submitBtn"
        variant=#solid
        color=#primary
        size=#large
        onPress={() => mutate()}
        label={translate(Lingui.msgTag`Submit`)}
      >
        <DialogUi.ButtonText>{React.string(translate(Lingui.msgTag`Submit`))}</DialogUi.ButtonText>
        {isPending
          ? <DialogUi.ButtonIcon icon=DialogUi.loaderIcon />
          : Bindings.ReactElements.falseNode}
      </DialogUi.Button>
    </Bindings.NativeView>
    {isAndroid
      ? <Bindings.NativeView style={Style.Object(dict{"height": JsValue.toUnknown(300)})} />
      : Bindings.ReactElements.falseNode}
  </>
})

let make = \"AppealForm"
