module Style = NativeStyle
module JsValue = Bindings.JsValue
module Profile = ProfileModeration
module Invite = ChatInviteUi
module Context = ChatInviteContext
module Ui = RescriptUi

type joinState = {code: option<string>}

type dialogs = {
  groupChatJoinDialogControl: BadgeUi.dialogControl,
  groupChatJoinState: Nullable.t<joinState>,
}

@module("#/components/intents/IntentDialogs")
external useIntentDialogs: unit => dialogs = "useIntentDialogs"

@module("#/state/preferences/ModerationOptions")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

@module("#/lib/once") external useCallOnce: unit => (unit => unit) => unit = "useCallOnce"

let useQueryClient = ReactQuery.useQueryClient
let useJoinLinkPreviewsQuery = JoinLinks.useJoinLinkPreviewsQuery
let setRequested = JoinLinks.setJoinLinkPreviewRequestedForCode
let invalidate = JoinLinks.invalidateJoinLinkPreviewsForCode
@get external joinedConvo: GroupChatQueryTypes.joinResponse => DmLexicon.convo = "convo"
let useJoin = RequestJoinGroupChat.useRequestJoinGroupChat
let useWithdraw = WithdrawJoinGroupChat.useWithdrawJoinGroupChatRequest

type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type navigateParams = {conversation: string}
@send external navigate: (navigation, [#MessagesConversation], navigateParams) => unit = "navigate"

type method
@module("#/lexicons") @scope(("chat", "bsky", "group")) external requestJoin: method = "requestJoin"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external withdrawJoinRequest: method = "withdrawJoinRequest"

@module("#/lib/xrpcErrorPolicy")
external matchError: (unknown, method) => option<string> = "matchXrpcError"

@module("#/lib/strings/errors") external isNetworkError: unknown => bool = "isNetworkError"
type warning = {status: string, convoId: option<string>}
@module("#/logger") @scope("logger") external warn: (string, warning) => unit = "warn"
@module("#/components/Toast") external toast: string => unit = "show"
@module("#/alf") @scope("atoms") external mb2xs: Style.t = "mb_2xs"
@module("#/alf") @scope("atoms") external text3xl: Style.t = "text_3xl"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external mlMd: Style.t = "ml_md"
@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"
@module("#/alf") @scope("atoms") external px2xl: Style.t = "px_2xl"
@get external contrast1000: Ui.palette => string = "contrast_1000"
@module("#/alf") external webProps: dict<unknown> => dict<unknown> = "web"
let webStyle = props => Ui.web(Style.Object(props))

module Button = {
  type props = {
    testID?: string,
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    color: [#primary | #secondary],
    size: [#large],
    style: Style.t,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"
