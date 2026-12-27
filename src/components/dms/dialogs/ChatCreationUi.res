module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module X = GroupChatJoinUi

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvoMethod: X.method = "getConvoForMembers"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external createGroupMethod: X.method = "createGroup"

@get external white: Ui.palette => string = "white"

let directError = (l, error) => {
  let fallback = l(Lingui.msg({message: "An issue occurred starting the chat, please try again."}))
  if X.isNetworkError(error) {
    l(Lingui.msg({message: "A network error occurred. Please check your internet connection."}))
  } else {
    switch X.matchError(error, getConvoMethod) {
    | Some("AccountSuspended") =>
      l(Lingui.msg({message: "Suspended accounts cannot participate in chat."}))
    | Some("BlockedActor") =>
      l(Lingui.msg({message: "This user has blocked you and cannot be messaged."}))
    | Some("MessagesDisabled") =>
      l(Lingui.msg({message: "This user has disabled chat and cannot be messaged."}))
    | Some("NotFollowedBySender") =>
      l(Lingui.msg({message: "Chat recipient is not followed by the sender."}))
    | Some("RecipientNotFound") =>
      l(Lingui.msg({message: "Unable to find the selected recipient."}))
    | _ => fallback
    }
  }
}

let groupError = (l, error) => {
  let fallback = l(
    Lingui.msg({message: "An issue occurred starting the group chat, please try again."}),
  )
  if X.isNetworkError(error) {
    l(Lingui.msg({message: "A network error occurred. Please check your internet connection."}))
  } else {
    switch X.matchError(error, createGroupMethod) {
    | Some("AccountSuspended") =>
      l(Lingui.msg({message: "Suspended accounts cannot participate in a group chat."}))
    | Some("BlockedActor") =>
      l(
        Lingui.msg({
          message: "One of the selected recipients has blocked you and cannot be messaged.",
        }),
      )
    | Some("NewAccountCannotCreateGroup") =>
      l(Lingui.msg({message: "You cannot create a group chat yet."}))
    | Some("NotFollowedBySender") =>
      l(Lingui.msg({message: "A selected recipient is not followed by the sender."}))
    | Some("RecipientNotFound") => l(Lingui.msg({message: "Unable to find a selected recipient."}))
    | Some("UserForbidsGroups") =>
      l(Lingui.msg({message: "One of the selected recipients does not allow group chats."}))
    | _ => fallback
    }
  }
}

let useCreation = (~l, ~ax, ~selectChat, ~logContext, ~directErrorLog, ~groupErrorLog) => {
  let {mutate: createChat} = GetConvoForMembers.useGetConvoForMembers({
    onSuccess: data => {
      selectChat(data.convo.id)
      if !JsValue.isTruthy(data.convo.lastMessage) {
        ax->PostUi.metric("chat:create", dict{"logContext": JsValue.toUnknown(logContext)})
      }
      ax->PostUi.metric("chat:open", dict{"logContext": JsValue.toUnknown(logContext)})
    },
    onError: error => {
      GroupChatQueryTypes.logError(directErrorLog, {safeMessage: error})
      DmMessageActionUi.toastWithOptions(directError(l, JsValue.toUnknown(error)), {kind: #error})
    },
  })
  let {mutate: createGroupChat} = CreateGroupChat.useCreateGroupChat({
    onSuccess: data => {
      selectChat(data.convo.id)
      ax->PostUi.metric("groupchat:create", dict{"logContext": JsValue.toUnknown(logContext)})
    },
    onError: error => {
      GroupChatQueryTypes.logError(groupErrorLog, {safeMessage: error})
      DmMessageActionUi.toastWithOptions(groupError(l, JsValue.toUnknown(error)), {kind: #error})
    },
  })
  (createChat, createGroupChat)
}

module Outer = {
  type options = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    testID: string,
    nativeOptions: options,
    onClose: option<unit => unit>,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Flow = {
  let make = InitiateChatFlow.\"InitiateChatFlow"
}

module Searchable = {
  let make = SearchablePeopleList.\"SearchablePeopleList"
}

module Fab = {
  type props = {
    testID: string,
    onPress: unit => unit,
    icon: React.element,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
  }

  @module("#/view/com/util/fab/FAB") external make: React.component<props> = "FAB"
}

@unboxed type numberUpdate = Update(float => float)
@module("react") external useFlowKey: float => (float, numberUpdate => unit) = "useState"

@get external groupChatsDisable: PostUi.features => string = "GroupChatsDisable"
