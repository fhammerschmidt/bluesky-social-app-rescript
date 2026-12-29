module U = ChatCreationUi
module Lingui = Bindings.Lingui
module Ui = RescriptUi
module JsValue = Bindings.JsValue

type props = {
  control: BadgeUi.dialogControl,
  onNewChat: string => unit,
  startInGroupChat?: bool,
  onClose?: unit => unit,
}

let \"NewChat" = ({control, onNewChat, ?startInGroupChat, ?onClose}: props) => {
  let startInGroupChat = startInGroupChat->Option.getOr(false)
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  let chatStatus = GetChatStatus.useChatActorStatusQuery()->ReactQuery.fullData
  let chatDisabled = chatStatus->Option.map(status => status.chatDisabled)->Option.getOr(false)
  let features = ax->PostUi.features
  let isGroupChatEnabled = !(features->PostUi.enabled(features->U.groupChatsDisable))
  let (createChat, createGroupChat) = U.useCreation(
    ~l,
    ~ax,
    ~selectChat=onNewChat,
    ~logContext="NewChatDialog",
    ~directErrorLog="Failed to create chat",
    ~groupErrorLog="Failed to create groupchat",
  )
  let onCreateChat = React.useCallback2(
    did => control->BadgeUi.closeThen(() => createChat([did])),
    (control, createChat),
  )
  let onCreateGroupChat = React.useCallback2(
    (members, name) => control->BadgeUi.closeThen(() => createGroupChat({members, name})),
    (control, createGroupChat),
  )
  let onSelectExistingChat = React.useCallback2(
    chatId => control->BadgeUi.closeThen(() => onNewChat(chatId)),
    (control, onNewChat),
  )
  let onPress = React.useCallback1(() => control->BadgeUi.openDialog, [control])
  let wrappedOnPress = requireEmailVerification(
    onPress,
    ~config={
      instructions: [
        React.jsxKeyed(
          Bindings.Lingui.transComponent,
          Lingui.msg({
            message: "Before you can message another user, you must first verify your email.",
          }),
          ~key="new-chat",
          (),
        ),
      ],
    },
  )
  <>
    {!chatDisabled
      ? <FAB
          testID="newChatFAB"
          onPress={_ => wrappedOnPress()}
          icon={React.jsx(
            SvgIconMessage.\"MessagePlus_Stroke2_Corner0_Rounded",
            dict{"size": JsValue.toUnknown("lg"), "fill": JsValue.toUnknown(t.palette->U.white)},
          )}
          accessibilityRole="button"
          accessibilityLabel={l(Lingui.msg({message: "New chat"}))}
          accessibilityHint=""
        />
      : React.null}
    <U.Outer control testID="newChatDialog" nativeOptions={{fullHeight: true}} onClose>
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      {isGroupChatEnabled
        ? <U.Flow
            key={startInGroupChat ? "group" : "default"}
            title={l(Lingui.msg({message: "New chat"}))}
            onSelectChat=onCreateChat
            onSelectGroupChat=onCreateGroupChat
            sortByMessageDeclaration=true
            startInGroupChat
          />
        : <U.Searchable
            title={l(Lingui.msg({message: "Start a new chat"}))}
            onSelectChat={chat =>
              switch chat {
              | SearchablePeopleList.User({did}) => onCreateChat(did)
              | SearchablePeopleList.Convo({id}) => onSelectExistingChat(id)
              }}
            sortByMessageDeclaration=true
          />}
    </U.Outer>
  </>
}

let \"NewChat" = React.component(\"NewChat")

let make = \"NewChat"
