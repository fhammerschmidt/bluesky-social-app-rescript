type chatCreateContext = [#ProfileHeader | #NewChatDialog | #SendViaChatDialog | #ConvoSettings]

type chatOpenContext = [
  | #ProfileHeader
  | #NewChatDialog
  | #ChatsList
  | #SendViaChatDialog
  | #ConvoSettings
]

type groupchatCreateContext = [#NewChatDialog | #SendViaChatDialog]

type chatCreate = {logContext: chatCreateContext}

type chatOpen = {logContext: chatOpenContext}

type chatMessageReplySend = {convoId: string, isGroup: bool}

type conversation = {convoId: string}

type groupchatCreate = {logContext: groupchatCreateContext}

type groupchatLandingPageView = {hasSession: bool}

type ownedConversation = {convoId: string, isOwner: bool}

type groupchatInviteLinkShareButtonPress = {convoId: string, method: [#post | #copy | #native]}

type groupchatInviteLinkShared = {convoId: string, method: [#post | #dm]}
