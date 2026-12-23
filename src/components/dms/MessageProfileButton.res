module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration

type props = {profile: Profile.view}
type navigation
type navigateParams = {conversation: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external navigate: (navigation, [#MessagesConversation], navigateParams) => unit = "navigate"
type emailInstructions = {instructions: array<React.element>}
type verifyEmail = (unit => unit, emailInstructions) => unit => unit

@module("#/lib/hooks/useRequireEmailVerification")
external useRequireEmailVerification: unit => verifyEmail = "useRequireEmailVerification"

type convo = {id: string}
type availability = {canChat: bool, convo: Nullable.t<convo>}
type query = {data: Nullable.t<availability>}

@module("#/state/queries/messages/get-convo-availability")
external useAvailability: string => query = "useGetConvoAvailabilityQuery"

type initiation = {convo: convo}
type initiateOptions = {onSuccess: initiation => unit, onError: unit => unit}
type initiateMutation = {mutate: array<string> => unit}

@module("#/state/queries/messages/get-convo-for-members")
external useInitiate: initiateOptions => initiateMutation = "useGetConvoForMembers"

@module("#/components/Toast") external showToast: string => unit = "show"

module LoadingView = {
  type props = {
    testID: string,
    @as("aria-hidden") ariaHidden: bool,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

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

let logContext = () => dict{"logContext": JsValue.toUnknown("ProfileHeader")}

let \"MessageProfileButton" = (props: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let navigation = useNavigation()
  let requireEmail = useRequireEmailVerification()
  let profile = props.profile
  let did = profile->Profile.did
  let {data: convoAvailability} = useAvailability(did)
  let {mutate: initiateConvo} = useInitiate({
    onSuccess: ({convo}) => {
      ax->PostUi.metric("chat:open", logContext())
      navigation->navigate(#MessagesConversation, {conversation: convo.id})
    },
    onError: () => showToast(l(Lingui.msg({message: "Failed to create conversation"}))),
  })
  let onPress = React.useCallback5(() => {
    switch convoAvailability {
    | Nullable.Value(data) if data.canChat =>
      switch data.convo {
      | Nullable.Value(convo) =>
        ax->PostUi.metric("chat:open", logContext())
        navigation->navigate(#MessagesConversation, {conversation: convo.id})
      | _ =>
        ax->PostUi.metric("chat:create", logContext())
        initiateConvo([did])
      }
    | _ => ()
    }
  }, (ax, navigation, did, initiateConvo, convoAvailability))
  let wrappedOnPress = requireEmail(
    onPress,
    {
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
