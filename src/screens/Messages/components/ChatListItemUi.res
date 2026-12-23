module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings
module JsValue = Bindings.JsValue

type portalProps = {children: React.element}

type portalGroup = {
  @as("Provider") provider: React.component<portalProps>,
  @as("Outlet") outlet: React.component<dict<unknown>>,
  @as("Portal") portal: React.component<portalProps>,
}

@module("#/components/Portal") external createPortalGroup: unit => portalGroup = "createPortalGroup"
let portal = createPortalGroup()

type props = {convo: DmLexicon.convo, showMenu?: bool, selected?: bool, children?: React.element}

type chatProps = {
  convo: Util.convoWithDetails,
  moderationOpts: Profile.options,
  showMenu: bool,
  selected: bool,
  children: option<React.element>,
}

type baseProps = {
  convo: Util.convoWithDetails,
  avatar: React.element,
  title: string,
  subtitle: option<string>,
  requestInfo: option<string>,
  accessibilityHint: string,
  isDeletedAccount: bool,
  isBlockedAccount: bool,
  primaryProfile: option<Profile.view>,
  primaryProfileModeration: option<Profile.decision>,
  showMenu: bool,
  selected: bool,
  showProfileBadges: bool,
  postAlerts: option<React.element>,
  children: option<React.element>,
}

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"

@module("#/state/cache/profile-shadow")
external useMaybeProfileShadow: option<Profile.view> => option<Profile.view> =
  "useMaybeProfileShadow"

type split = {isWithinLeftPanel: bool}
@module("./splitView/context") external useSplitView: unit => split = "useIsWithinSplitView"
@get external blocked: Profile.decision => bool = "blocked"
@get external alerts: Profile.ui => array<BlockedByListDialog.cause> = "alerts"
@get external unreadCount: DmLexicon.convo => float = "unreadCount"
@get external muted: DmLexicon.convo => bool = "muted"

@get
external unreadJoinRequestCount: DmLexicon.groupDetails => option<float> = "unreadJoinRequestCount"

@module("#/state/queries/messages/list-join-requests")
external joinThreshold: float = "JOIN_REQUESTS_THRESHOLD"

type deleted = {sentAt: string}
type system = {sentAt: string, data: unknown}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external deletedMessage: Lex.schema<deleted> = "deletedMessageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemMessage: Lex.schema<system> = "systemMessageView"

@new external jsDate: string => Date.t = "Date"

type focusNativeEvent = {relatedTarget: Nullable.t<unknown>}
type focusEvent = {nativeEvent: focusNativeEvent}
type longPressEvent = {currentTarget: unknown}
@module("#/components/Menu") external useMenuControl: unit => ConvoUi.menuControl = "useMenuControl"
@get external isOpen: ConvoUi.menuControl => bool = "isOpen"
@send external openMenu: (ConvoUi.menuControl, Ui.gestureEvent) => unit = "open"
@send external openLongPressMenu: (ConvoUi.menuControl, longPressEvent) => unit = "open"
@send external preventDefault: Ui.gestureEvent => unit = "preventDefault"

@module("#/state/queries/messages/conversation")
external precache: (ConvoUi.queryClient, DmLexicon.convo) => unit = "precacheConvoQuery"

@module("#/lib/notifications/notifications")
external decrementBadgeCount: float => promise<unknown> = "decrementBadgeCount"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external longPress: haptics => unit = "longPress"
type breakpoints = {gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@get external primary25: Ui.palette => string = "primary_25"
@get external contrast0: Ui.palette => string = "contrast_0"
@get external contrast200: Ui.palette => string = "contrast_200"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/alf") @scope("atoms") external mxSm: Style.t = "mx_sm"
@module("#/alf") @scope("atoms") external pointerEventsNone: Style.t = "pointer_events_none"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external mr2xs: Style.t = "mr_2xs"

module FocusView = {
  type props = {
    onMouseEnter: unit => unit,
    onMouseLeave: unit => unit,
    onFocus: focusEvent => unit,
    onBlur: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module GestureAction = {
  type action = {threshold: float, color: string, icon: TEMPLATE.icon, action: unit => unit}
  type actions = {leftFirst: action, leftSecond?: action}
  type props = {actions: actions, children: React.element}

  @module("#/lib/custom-animations/GestureActionView")
  external make: React.component<props> = "GestureActionView"
}

module PreviewableUserAvatar = {
  type props = {profile: Profile.view, size: float, moderation: Profile.ui}

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module PostAlerts = {
  type props = {modui: Profile.ui, style: Style.t}
  @module("#/components/moderation/PostAlerts") external make: React.component<props> = "PostAlerts"
}

type accessAction = {name: string, label: string}
@unboxed type pressResult = | @as(false) False | @as(undefined) Undefined

module Link = {
  type props = {
    to: string,
    action: [#navigate | #push],
    label: string,
    accessibilityHint: string,
    accessibilityActions: option<array<accessAction>>,
    onPressIn: unit => unit,
    onPress: Ui.gestureEvent => pressResult,
    onLongPress: option<longPressEvent => unit>,
    onAccessibilityAction: option<longPressEvent => unit>,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

@module("#/alf/tokens") @scope("space") external spaceMd: float = "md"
@module("#/alf/tokens") @scope("space") external spaceLg: float = "lg"
