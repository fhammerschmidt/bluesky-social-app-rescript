module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Report = AfterReportUi
module Actions = DmMessageActionUi
module Profile = ProfileModeration
module ButtonText = BadgeUi.ButtonText

type props = {control: BadgeUi.dialogControl, params: Report.params, currentScreen: Report.screen}
type doneProps = {convoId: string, currentScreen: Report.screen, profile: Profile.view}

let \"DoneStep" = (props: doneProps) => {
  let l = Lingui.useLingui().translate
  let navigation = Report.useNavigation()
  let control = Report.useDialogContext()
  let {gtMobile} = Report.useBreakpoints()
  let t = Ui.useTheme()
  let (actions, setActions) = Report.useActions(["block", "leave"])
  let shadow = Report.useProfileShadow(props.profile)
  let (queueBlock, _) = Report.useBlockMutationQueue(shadow)
  let handleActionsChange = newActions => {
    let hadBlock = actions->Array.includes("block")
    let hasBlock = newActions->Array.includes("block")
    if !hadBlock && hasBlock {
      setActions(newActions->Array.includes("leave") ? newActions : [...newActions, "leave"])
    } else if hadBlock && !hasBlock {
      setActions(newActions->Array.filter(action => action !== "leave"))
    } else {
      setActions(newActions)
    }
  }
  let {mutate: leaveConvo} = LeaveConversation.useLeaveConvo(
    Some(props.convoId),
    {
      onMutate: () => {
        if props.currentScreen == #conversation {
          navigation->Report.dispatch(
            NavigationActions.getMessagesNavigationAction(
              Some({animation: #pop}),
              Some(ReactNavigation.getState(navigation)),
              Some(#replace),
            ),
          )
        }
      },
      onError: _ =>
        Actions.toastWithOptions(l(Lingui.msg({message: "Could not leave chat"})), {kind: #error}),
    },
  )
  let done = l(Lingui.msg({message: "Done"}))
  let (btnText, toastMsg) = if (
    actions->Array.includes("leave") && actions->Array.includes("block")
  ) {
    (
      l(
        Lingui.msg({
          message: "Block and leave",
          context: "button",
          comment: "After-report action for a conversation",
        }),
      ),
      Some(l(Lingui.msg({message: "Conversation left", context: "toast"}))),
    )
  } else if actions->Array.includes("leave") {
    (
      l(
        Lingui.msg({
          message: "Leave conversation",
          context: "button",
          comment: "After-report action for a conversation",
        }),
      ),
      Some(l(Lingui.msg({message: "Conversation left", context: "toast"}))),
    )
  } else if actions->Array.includes("block") {
    (
      l(
        Lingui.msg({
          message: "Block user",
          context: "button",
          comment: "After-report action for a conversation",
        }),
      ),
      Some(l(Lingui.msg({message: "User blocked", context: "toast"}))),
    )
  } else {
    (done, None)
  }
  let onPressPrimaryAction = () =>
    control->Report.closeWithCallback(() => {
      if actions->Array.includes("block") {
        queueBlock()->ignore
      }
      if actions->Array.includes("leave") {
        leaveConvo()
      }
      switch toastMsg {
      | Some(message) if message !== "" => Actions.toastWithOptions(message, {kind: #success})
      | _ => ()
      }
    })
  <View style={Report.gap2xl}>
    <View style={Style.Array([Ui.justifyCenter, gtMobile ? Ui.gapSm : Ui.gapXs])}>
      <Ui.Text style={Style.Array([Ui.text2xl, Ui.fontSemiBold])}>
        {Lingui.trans(Lingui.msg({message: "Report submitted"}))}
      </Ui.Text>
      <Ui.Text style={Style.Array([Ui.textMd, Style.Object(t.atoms.text_contrast_medium)])}>
        {Lingui.trans(Lingui.msg({message: "Our moderation team has received your report."}))}
      </Ui.Text>
    </View>
    <Report.Group
      label={l(Lingui.msg({message: "Block user and/or leave this conversation"}))}
      values=actions
      onChange=handleActionsChange
    >
      <View style={Style.Array([Ui.gapMd])}>
        <Report.Item name="block" label={l(Lingui.msg({message: "Block user"}))}>
          {React.jsx(Report.Checkbox.make, dict{})}
          <Report.LabelText style={Style.Array([Ui.textMd])}>
            {Lingui.trans(Lingui.msg({message: "Block user"}))}
          </Report.LabelText>
        </Report.Item>
        <Report.Item
          name="leave"
          label={l(Lingui.msg({message: "Leave conversation"}))}
          disabled={actions->Array.includes("block")}
        >
          {React.jsx(Report.Checkbox.make, dict{})}
          <Report.LabelText style={Style.Array([Ui.textMd])}>
            {Lingui.trans(Lingui.msg({message: "Leave conversation"}))}
          </Report.LabelText>
        </Report.Item>
      </View>
    </Report.Group>
    <View style={Style.Array([Ui.gapSm])}>
      <Report.Button
        label=btnText
        onPress=onPressPrimaryAction
        size=#large
        color={actions->Array.length > 0 ? #negative : #primary}
      >
        <ButtonText>{React.string(btnText)}</ButtonText>
      </Report.Button>
      <Report.Button
        label={l(Lingui.msg({message: "Close"}))}
        onPress={() => control->BadgeUi.close}
        size=#large
        color=#secondary
      >
        <ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</ButtonText>
      </Report.Button>
    </View>
  </View>
}

let \"DoneStep" = React.component(\"DoneStep")

type innerProps = {params: Report.params, currentScreen: Report.screen}

let \"DialogInner" = (props: innerProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let control = Report.useDialogContext()
  let query = ProfileQueries.useProfileQuery({did: Some(props.params.did)})
  if query->ReactQuery.fullPendingObserved {
    <View style={Style.Array([Ui.wFull, Report.py5xl, Ui.alignCenter])}>
      <Report.Loader size=#lg />
    </View>
  } else {
    switch query->ReactQuery.fullDataObserved {
    | Nullable.Value(profile)
      if !(query->ReactQuery.fullErrorFlagObserved) && JsValue.isTruthy(profile) =>
      React.jsx(
        \"DoneStep",
        {convoId: props.params.convoId, currentScreen: props.currentScreen, profile},
      )
    | _ =>
      <View style={Style.Array([Ui.wFull, Ui.gapLg])}>
        <View style={Style.Array([Ui.justifyCenter, Ui.gapSm])}>
          <Ui.Text style={Style.Array([Ui.text2xl, Ui.fontSemiBold])}>
            {Lingui.trans(Lingui.msg({message: "Report submitted"}))}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textMd, Style.Object(t.atoms.text_contrast_medium)])}>
            {Lingui.trans(Lingui.msg({message: "Our moderation team has received your report."}))}
          </Ui.Text>
        </View>
        <Report.Button
          label={l(Lingui.msg({message: "Close"}))}
          onPress={() => control->BadgeUi.close}
          size=#large
          color=#secondary
        >
          <ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</ButtonText>
        </Report.Button>
      </View>
    }
  }
}

let \"DialogInner" = React.component(\"DialogInner")

let \"BlockOrLeaveDialogInner" = (props: props) => {
  let l = Lingui.useLingui().translate
  <Report.Outer control={props.control} nativeOptions={{preventExpansion: true}}>
    {React.jsx(Report.Handle.make, dict{})}
    <Report.ScrollableInner
      label={l(
        Lingui.msg({message: "Would you like to block this user and/or leave this conversation?"}),
      )}
      style={Style.Array([Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.0)}))])}
    >
      {React.jsx(\"DialogInner", {params: props.params, currentScreen: props.currentScreen})}
      {React.jsx(Report.Close.make, dict{})}
    </Report.ScrollableInner>
  </Report.Outer>
}

let \"AfterReportConversationDialog" = React.memo(React.component(\"BlockOrLeaveDialogInner"))

let make = \"AfterReportConversationDialog"
