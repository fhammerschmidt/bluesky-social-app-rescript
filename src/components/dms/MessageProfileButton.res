module Ui = RescriptUi
module Style = NativeStyle
module Profile = ProfileModeration

type props = {profile: Profile.view}
type navigation
type navigateParams = {conversation: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external navigate: (navigation, [#MessagesConversation], navigateParams) => unit = "navigate"

@module("#/components/Toast") external showToast: string => unit = "show"

module LoadingView = NativeView.Styled

module Button = {
  type props = {
    accessibilityRole: [#button],
    testID: string,
    size: [#small],
    color: [#secondary],
    variant: [#solid],
    shape: [#round],
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let \"MessageProfileButton" = (props: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let navigation = useNavigation()
  let requireEmail = UseRequireEmailVerification.useRequireEmailVerification()
  let profile = props.profile
  let did = profile->Profile.did
  let convoAvailability = GetConvoAvailability.useGetConvoAvailabilityQuery(did, None).data
  let {mutate: initiateConvo} = GetConvoForMembers.useGetConvoForMembers({
    onSuccess: ({convo}) => {
      ax->PostUi.metricEvent(MetricEvent.chatOpen, {logContext: #ProfileHeader})
      navigation->navigate(#MessagesConversation, {conversation: convo.id})
    },
    onError: _ => showToast(l(Lingui.msg({message: "Failed to create conversation"}))),
  })
  let onPress = React.useCallback5(() => {
    switch convoAvailability {
    | Nullable.Value(data) if data.canChat =>
      switch data.convo {
      | Some(convo) =>
        ax->PostUi.metricEvent(MetricEvent.chatOpen, {logContext: #ProfileHeader})
        navigation->navigate(#MessagesConversation, {conversation: convo.id})
      | _ =>
        ax->PostUi.metricEvent(MetricEvent.chatCreate, {logContext: #ProfileHeader})
        initiateConvo([did])
      }
    | _ => ()
    }
  }, (ax, navigation, did, initiateConvo, convoAvailability))
  let wrappedOnPress = requireEmail(
    onPress,
    ~config={
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msg({
            message: "Before you can message another user, you must first verify your email.",
          }),
          ~key="message",
          (),
        ),
      ],
    },
  )
  switch convoAvailability {
  | Nullable.Null | Nullable.Undefined if Util.canBeMessaged(profile) =>
    <LoadingView
      testID="dmBtnLoading"
      ariaHidden=true
      style={Style.Array([
        Ui.justifyCenter,
        Ui.alignCenter,
        Style.Object(t.atoms.bg_contrast_25),
        Ui.roundedFull,
        Style.Object(dict{"width": JsValue.toUnknown(33.0), "height": JsValue.toUnknown(33.0)}),
      ])}
    >
      {React.jsx(
        SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("md"),
          "style": JsValue.toUnknown(
            Style.Array([
              Style.Object(t.atoms.text),
              Style.Object(dict{"opacity": JsValue.toUnknown(0.3)}),
            ]),
          ),
        },
      )}
    </LoadingView>
  | Nullable.Value(data) if data.canChat =>
    <>
      <Button
        accessibilityRole=#button
        testID="dmBtn"
        size=#small
        color=#secondary
        variant=#solid
        shape=#round
        label={l(Lingui.msgTag`Message ${Lingui.Text(PostUi.handle(profile))}`)}
        style={Style.Array([Ui.justifyCenter])}
        onPress=wrappedOnPress
      >
        <ButtonIcon icon={SvgIconMessage.\"Message_Stroke2_Corner0_Rounded"} size=#md />
      </Button>
    </>
  | _ => React.null
  }
}

let \"MessageProfileButton" = React.component(\"MessageProfileButton")

let make = \"MessageProfileButton"
