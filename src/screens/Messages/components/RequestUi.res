module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
// Button accepts open-ended native/web props. Keep this boundary as an ordinary
// JS dictionary so rest/spread retains unknown enumerable properties and symbols.
type rawProps = dict<unknown>
@get external convoDetails: rawProps => Util.convoWithDetails = "convo"
@get external convoView: rawProps => dict<unknown> = "convo"
@get external convoId: dict<unknown> => string = "id"
@get external profile: rawProps => Profile.view = "profile"
@get external size: rawProps => option<string> = "size"
@get external color: rawProps => option<string> = "color"
@get external label: rawProps => option<string> = "label"
@get external icon: rawProps => option<bool> = "icon"
@get external showDelete: rawProps => option<bool> = "showDeleteConvo"
@get external screen: rawProps => AfterReportUi.screen = "currentScreen"
@get external onAccept: rawProps => option<unit => unit> = "onAcceptConvo"

let rest = (props, keys) => {
  let result = dict{...props}
  keys->Array.forEach(key => result->Dict.delete(key))
  result
}

@module("@react-navigation/native") @scope("StackActions")
external stackPop: unit => AfterReportUi.action = "pop"

type navigateParams = {conversation: string, accept: bool}

@send
external navigate: (AfterReportUi.navigation, [#MessagesConversation], navigateParams) => unit =
  "navigate"

@module("#/state/queries/messages/conversation")
external precache: (ConvoUi.queryClient, dict<unknown>) => unit = "precacheConvoQuery"

type acceptOptions = {onMutate: unit => unit, onError: unit => unit}
type acceptMutation = {mutate: unit => unit, isPending: bool}

@module("#/state/queries/messages/accept-conversation")
external useAccept: (string, acceptOptions) => acceptMutation = "useAcceptConversation"

type email = {needsEmailVerification: bool}
@module("#/state/email-verification") external useEmail: unit => email = "useEmail"
type emailControl

@module("#/components/dialogs/EmailDialog")
external useEmailControl: unit => emailControl = "useEmailDialogControl"

type emailScreen

@module("#/components/dialogs/EmailDialog") @scope("EmailDialogScreenID")
external verify: emailScreen = "Verify"

type emailConfig = {id: emailScreen, instructions: array<React.element>}
@send external openEmail: (emailControl, emailConfig) => unit = "open"

module Root = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module Outer = {
  type props = {showCancel: bool, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@send external markConvoAccepted: Util.convoState => unit = "markConvoAccepted"
@module("#/alf") @scope("atoms") external p2xl: Style.t = "p_2xl"
@module("#/alf") @scope("atoms") external ptSm: Style.t = "pt_sm"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"

module LinearGradient = {
  type props = {colors: array<string>, style: Style.t, pointerEvents: [#none]}
  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

module KnownFollowers = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    minimal: bool,
    showIfEmpty: bool,
  }

  @module("#/components/KnownFollowers") external make: React.component<props> = "KnownFollowers"
}

module Avatar = {
  type props = {profile: Profile.view, size: float, moderation: Profile.ui}

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

@module("#/components/Typography") external rawText: React.component<dict<unknown>> = "Text"

@module("#/state/queries/messages/list-join-requests")
external joinThreshold: float = "JOIN_REQUESTS_THRESHOLD"

@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"
@module("#/alf") @scope(("tokens", "space")) external spaceXl: float = "xl"
type animationBuilder
@module("react-native-reanimated") external fadeIn: animationBuilder = "FadeIn"
@module("react-native-reanimated") external fadeOut: animationBuilder = "FadeOut"
@send external duration: (animationBuilder, float) => animationBuilder = "duration"
@send external delay: (animationBuilder, float) => animationBuilder = "delay"

module AnimatedView = {
  type props = {
    entering: animationBuilder,
    exiting: animationBuilder,
    style: Style.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module GlassView = {
  type props = {
    style: Style.t,
    isInteractive: bool,
    glassEffectStyle: [#regular],
    tintColor: string,
    fallbackStyle: Style.t,
    children: React.element,
  }

  @module("#/components/GlassView") external make: React.component<props> = "GlassView"
}

module Pressable = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop: RescriptUi.hitSlop,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

@module("#/alf") @scope("atoms") external z50: Style.t = "z_50"
