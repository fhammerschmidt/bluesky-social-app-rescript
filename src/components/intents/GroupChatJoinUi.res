module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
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

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

@module("#/lib/once") external useCallOnce: unit => (unit => unit) => unit = "useCallOnce"

type queryClient
@module("@tanstack/react-query") external useQueryClient: unit => queryClient = "useQueryClient"
type previewData = Invite.previewData
type queryProps = {codes: option<array<string>>, hasSession: bool, staleTime: float}
type query = {data: Nullable.t<previewData>, error: Nullable.t<unknown>, isLoading: bool}

@module("#/state/queries/join-links")
external useJoinLinkPreviewsQuery: queryProps => query = "useJoinLinkPreviewsQuery"

@module("#/state/queries/join-links")
external setRequested: (queryClient, string, bool) => unit = "setJoinLinkPreviewRequestedForCode"

@module("#/state/queries/join-links")
external invalidate: (queryClient, string) => promise<unknown> = "invalidateJoinLinkPreviewsForCode"

type joinedConvo = {id: string}
type joinResponse = {status: string, convo: Nullable.t<joinedConvo>}
@get external joinedConvo: joinResponse => joinedConvo = "convo"
type joinOptions = {onSuccess: joinResponse => unit, onError: unknown => unit}
type codeParams = {code: string}
type joinMutation = {mutate: codeParams => unit, isPending: bool}

@module("#/state/queries/messages/request-join-group-chat")
external useJoin: joinOptions => joinMutation = "useRequestJoinGroupChat"

type withdrawOptions = {onSuccess: unit => unit, onError: unknown => unit}
type convoParams = {convoId: string}
type withdrawMutation = {mutate: convoParams => unit, isPending: bool}

@module("#/state/queries/messages/withdraw-join-group-chat")
external useWithdraw: withdrawOptions => withdrawMutation = "useWithdrawJoinGroupChatRequest"

type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type navigateParams = {conversation: string}
@send external navigate: (navigation, [#MessagesConversation], navigateParams) => unit = "navigate"

type method
@module("#/lexicons") @scope(("chat", "bsky", "group")) external requestJoin: method = "requestJoin"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external withdrawJoinRequest: method = "withdrawJoinRequest"

@module("#/lib/xrpc-error")
external matchError: (unknown, method) => option<string> = "matchXrpcError"

@module("#/lib/strings/errors") external isNetworkError: unknown => bool = "isNetworkError"
type warning = {status: string, convoId: option<string>}
@module("#/logger") @scope("logger") external warn: (string, warning) => unit = "warn"
@module("#/components/Toast") external toast: string => unit = "show"
type interaction = {state: bool, onIn: unit => unit, onOut: unit => unit}

@module("#/components/hooks/useInteractionState")
external useInteractionState: unit => interaction = "useInteractionState"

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
