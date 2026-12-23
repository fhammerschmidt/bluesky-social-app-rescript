module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

@get external moderationOverride: DmLexicon.groupDetails => bool = "lockStatusModerationOverride"
@get external bgContrast50: RescriptUi.themeAtoms => RescriptUi.colorAtom = "bg_contrast_50"
@get external negative500: RescriptUi.palette => string = "negative_500"
@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("#/alf") @scope("atoms") external mrSm: Style.t = "mr_sm"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external myMd: Style.t = "my_md"
@module("#/alf") @scope("atoms") external flexColReverse: Style.t = "flex_col_reverse"

module FooterPressable = {
  type props = {
    accessibilityRole: [#button],
    hitSlop: RescriptUi.hitSlop,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type leaveOptions = {onSuccess: unit => unit, onError: unknown => unit}
type mutation = {mutate: unit => unit}

@module("#/state/queries/messages/leave-conversation")
external useLeaveConvo: (string, leaveOptions) => mutation = "useLeaveConvo"

type lockParams = {lock: bool}
type lockMutation = {mutate: lockParams => unit}

@module("#/state/queries/messages/lock-conversation")
external useLockConvo: (string, leaveOptions) => lockMutation = "useLockConvo"

type method

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external unlockConvoMethod: method = "unlockConvo"

@module("#/lib/xrpc-error")
external matchError: (unknown, method) => option<[#ConvoLockedByModeration]> = "matchXrpcError"

type errorDetails = {message: unknown}
@module("#/logger") @scope("logger") external logError: (string, errorDetails) => unit = "error"

module LeaveChatPrompt = {
  type props = {control: BadgeUi.dialogControl, groupName: string, onConfirm: unit => unit}

  @module("#/screens/Messages/ConversationSettings/prompts")
  external make: React.component<props> = "LeaveChatPrompt"
}

module AppealButton = {
  type props = {
    testID: string,
    color: [#secondary_inverted | #secondary | #primary],
    size: [#large],
    variant?: [#solid],
    onPress: unit => unit,
    label: string,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DialogOuter = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogScrollable = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module DialogInput = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    autoFocus: bool,
    numberOfLines: float,
    multiline: bool,
    maxLength: float,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

type client

@module("#/state/session")
external useFirstPartyProxyClient: unit => client = "useFirstPartyProxyClient"

@module("#/lib/constants") external modProxyService: string = "MOD_PROXY_SERVICE"
type subject = {@as("$type") tag: [#"com.atproto.admin.defs#repoRef"], did: string}
type appealParams = {subject: subject, reason: string}
type appealOptions = {service: string}

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appealMethod: method = "appealActionedSubject"

@send
external submitAppeal: (client, method, appealParams, appealOptions) => promise<unknown> = "call"

type appealMutationOptions = {
  mutationFn: unit => promise<unit>,
  onError: unknown => unit,
  onSuccess: unit => unit,
}

type appealMutation = {mutate: unit => unit, isPending: bool}

@module("@tanstack/react-query")
external useAppealMutation: appealMutationOptions => appealMutation = "useMutation"

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module PendingIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

type errorItem = {
  @as("type") kind: [#error],
  code: [#firehoseFailed | #historyFailed],
  retry?: unit => unit,
}

@send external retryError: errorItem => unit = "retry"

@module("#/components/Link")
external createStaticClick: (unit => unit) => dict<unknown> = "createStaticClick"

@module("#/components/Link") external inlineLink: React.component<dict<unknown>> = "InlineLinkText"
@module("#/alf") @scope("atoms") external mxMd: Style.t = "mx_md"
@get external negative400: RescriptUi.palette => string = "negative_400"
