module U = ChatCreationUi
module Lingui = Bindings.Lingui
type props = {control: BadgeUi.dialogControl, onSelectChat: string => unit}

module Inner = {
  type props = {control: BadgeUi.dialogControl, flowKey: float, onSelectChat: string => unit}

  let make = ({control, flowKey, onSelectChat}: props) => {
    let l = Lingui.useLingui().translate
    let ax = PostUi.useAnalytics()
    let features = ax->PostUi.features
    let isGroupChatEnabled = !(features->PostUi.enabled(features->U.groupChatsDisable))
    let (createChat, createGroupChat) = U.useCreation(
      ~l,
      ~ax,
      ~selectChat=onSelectChat,
      ~logContext="SendViaChatDialog",
      ~directErrorLog="Failed to share post to chat",
      ~groupErrorLog="Failed to share post to group chat",
    )
    let onSelectExistingChat = React.useCallback2(
      chatId => control->BadgeUi.closeThen(() => onSelectChat(chatId)),
      (control, onSelectChat),
    )
    let onCreateChat = React.useCallback2(
      did => control->BadgeUi.closeThen(() => createChat([did])),
      (control, createChat),
    )
    let onCreateGroupChat = React.useCallback2(
      (members, name) => control->BadgeUi.closeThen(() => createGroupChat({members, name})),
      (control, createGroupChat),
    )
    isGroupChatEnabled
      ? <U.Flow
          key={Float.toString(flowKey)}
          title={l(Lingui.msg({message: "Send post to..."}))}
          onSelectChat=onCreateChat
          onSelectExistingChat
          onSelectGroupChat=onCreateGroupChat
          showRecentConvos=true
          sortByMessageDeclaration=true
        />
      : <U.Searchable
          title={l(Lingui.msg({message: "Send post to..."}))}
          onSelectChat={chat =>
            switch chat {
            | SearchablePeopleList.User({did}) => onCreateChat(did)
            | SearchablePeopleList.Convo({id}) => onSelectExistingChat(id)
            }}
          showRecentConvos=true
          sortByMessageDeclaration=true
        />
  }

  let make = React.component(make)
}

let \"SendViaChatDialog" = ({control, onSelectChat}: props) => {
  let (flowKey, setFlowKey) = U.useFlowKey(0.)
  let onClose = React.useCallback0(() => setFlowKey(U.Update(key => key +. 1.)))
  <U.Outer
    control
    testID="sendViaChatChatDialog"
    nativeOptions={{fullHeight: true}}
    onClose={Some(onClose)}
  >
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    <Inner control flowKey onSelectChat />
  </U.Outer>
}

let \"SendViaChatDialog" = React.component(\"SendViaChatDialog")

let make = \"SendViaChatDialog"
