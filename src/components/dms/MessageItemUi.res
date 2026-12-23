module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
module Animated = Bindings.Reanimated
module Lingui = Bindings.Lingui
module RichText = Bindings.RichText
module Lex = LexiconBindings

type deleted = {id: string, sender: DmLexicon.sender}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external deletedMessage: Lex.schema<deleted> = "deletedMessageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external beforeJoined: Lex.schema<unknown> = "messageBeforeUserJoinedGroupView"

@get external replyTo: DmLexicon.message => Nullable.t<unknown> = "replyTo"
@get external facets: DmLexicon.message => option<array<RichText.facet>> = "facets"
type reply = Message(DmLexicon.message) | Deleted(deleted) | BeforeJoined

let narrowReply = raw =>
  switch Lex.asType(DmLexicon.messageView, raw) {
  | Nullable.Value(message) => Some(Message(message))
  | _ =>
    switch Lex.asType(deletedMessage, raw) {
    | Nullable.Value(message) => Some(Deleted(message))
    | _ if Lex.isType(beforeJoined, raw) => Some(BeforeJoined)
    | _ => None
    }
  }

let senderDid = reply =>
  switch reply {
  | Message(message) => GetMessageInfo.senderDid(message.sender)
  | Deleted(message) => Some(message.sender.did)
  | BeforeJoined => None
  }

type messageItem = {
  @as("type") kind: [#message | #"pending-message"],
  message: DmLexicon.message,
  failed?: bool,
  retry?: unit => unit,
}

@send external retryMessage: messageItem => unit = "retry"

@module("#/state/cache/profile-shadow")
external useMaybeProfileShadow: option<Profile.view> => option<Profile.view> =
  "useMaybeProfileShadow"

@module("#/state/queries/unstable-profile-cache")
external cacheProfile: (ConvoUi.queryClient, Profile.view) => unit = "unstableCacheProfileView"

type associated = {labeler: bool}
@get external associated: Profile.view => Nullable.t<associated> = "associated"
type viewer = {blocking: Nullable.t<string>, blockingByList: Nullable.t<unknown>}
@get external viewer: Profile.view => Nullable.t<viewer> = "viewer"

let isBlocking = profile =>
  switch profile->viewer {
  | Nullable.Value(viewer) => JsValue.isTruthy(viewer.blocking)
  | _ => false
  }

let blockedByList = profile =>
  switch profile->viewer {
  | Nullable.Value(viewer) => JsValue.isTruthy(viewer.blockingByList)
  | _ => false
  }

@module("#/alf/typography") external isOnlyEmoji: string => bool = "isOnlyEmoji"
@module("react-native-reanimated") external withDelay: (float, float) => float = "withDelay"
type animationBuilder
@module("react-native-reanimated") external fadeIn: animationBuilder = "FadeIn"
@module("react-native-reanimated") external fadeOut: animationBuilder = "FadeOut"
@module("react-native-reanimated") external zoomIn: animationBuilder = "ZoomIn"
@module("react-native-reanimated") external zoomOut: animationBuilder = "ZoomOut"
@module("react-native-reanimated") external linearTransition: animationBuilder = "LinearTransition"
@send external springify: (animationBuilder, float) => animationBuilder = "springify"
@send external delay: (animationBuilder, float) => animationBuilder = "delay"
@module("#/alf") external nativeAnimation: animationBuilder => option<animationBuilder> = "native"

module AnimatedView = {
  type props = {
    style: Style.t,
    entering?: animationBuilder,
    exiting?: animationBuilder,
    layout?: animationBuilder,
    accessibilityHint?: string,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module LayoutConfig = {
  type props = {skipEntering: bool, skipExiting: bool, children: React.element}
  @module("react-native-reanimated") external make: React.component<props> = "LayoutAnimationConfig"
}

module Avatar = {
  type props = {
    profile: Profile.view,
    size: float,
    @as("type") kind: [#labeler | #user],
    onBeforePress: unit => unit,
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module AvatarPlaceholder = {
  type props = {size: float}
  @module("#/components/ProfileCard") external make: React.component<props> = "AvatarPlaceholder"
}

module RichTextView = {
  type props = {
    value: RichText.t,
    style: Style.t,
    interactiveStyle: Style.t,
    enableTags: bool,
    emojiMultiplier: float,
    shouldProxyLinks: bool,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module ReactionPressable = {
  type props = {
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: option<string>,
    style: Style.t,
    onPress: option<unit => unit>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module ReplyButton = {
  type props = {
    label: string,
    disabled: bool,
    onPress: option<unit => unit>,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module BlockedButton = {
  type props = {
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type gesture
@send external preventDefault: gesture => unit = "preventDefault"

module RetryLink = {
  type props = {
    label: string,
    to: string,
    onPress: gesture => option<bool>,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module PromptOuter = {
  type props = {control: BadgeUi.dialogControl, children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Outer"
}

module PromptContent = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Content"
}

module PromptTitle = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "TitleText"
}

module PromptDescription = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "DescriptionText"
}

module PromptActions = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Actions"
}

module PromptAction = {
  type props = {onPress: unit => unit, cta: string, color: [#primary | #secondary]}
  @module("#/components/Prompt") external make: React.component<props> = "Action"
}

@module("@lingui/core/macro")
external replyMsgTag: taggedTemplate<Null.t<string>, Lingui.descriptor> = "msg"

@module("@lingui/core/macro")
external pluralCount: (float, Lingui.pluralOptions) => string = "plural"

@module("#/alf") @scope("atoms") external my2xs: Style.t = "my_2xs"
@module("#/alf") @scope("atoms") external py2xs: Style.t = "py_2xs"
@module("#/alf") @scope("atoms") external pb2xs: Style.t = "pb_2xs"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external p2xs: Style.t = "p_2xs"
@module("#/alf") @scope("atoms") external pl0: Style.t = "pl_0"
@module("#/alf") @scope("atoms") external justifyEnd: Style.t = "justify_end"
@module("#/alf") @scope("atoms") external textLeft: Style.t = "text_left"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@module("#/alf") @scope("atoms") external italic: Style.t = "italic"
@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"
@module("#/alf") @scope("atoms") external plMd: Style.t = "pl_md"
@module("#/alf") @scope("atoms") external roundedMd: Style.t = "rounded_md"
@module("#/alf") @scope("atoms") external flexCol: Style.t = "flex_col"
@module("#/alf") @scope("atoms") external bottom0: Style.t = "bottom_0"
@module("#/alf") @scope("atoms") external z50: Style.t = "z_50"
@module("#/alf") @scope("atoms") external mtMd: Style.t = "mt_md"
@module("#/alf") @scope("atoms") external mxSm: Style.t = "mx_sm"
@module("#/alf") @scope("atoms") external mxMd: Style.t = "mx_md"
@module("#/alf") @scope("atoms") external mxLg: Style.t = "mx_lg"
@module("#/alf") @scope("atoms") external leadingTight: Style.t = "leading_tight"
@module("#/alf") @scope(("atoms", "mt_2xs")) external mt2xsValue: float = "marginTop"
@module("#/alf") @scope(("atoms", "mb_sm")) external mbSmValue: float = "marginBottom"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"
@module("#/alf") @scope("utils") external alpha: (string, float) => string = "alpha"
@get external white: RescriptUi.palette => string = "white"
@get external primary900: RescriptUi.palette => string = "primary_900"
@get external negative400: RescriptUi.palette => string = "negative_400"
@get external shadowXs: RescriptUi.themeAtoms => RescriptUi.colorAtom = "shadow_xs"

@get
external borderContrastHigh: RescriptUi.themeAtoms => RescriptUi.colorAtom = "border_contrast_high"

@get external borderColor: RescriptUi.colorAtom => string = "borderColor"
type platformInsets = {android: Style.t, ios: Style.t, web: Style.t}
@module("#/alf") external platformInsets: platformInsets => Style.t = "platform"
type platformNumber = {android: float, @as("default") default_: float}
@module("#/alf") external platformNumber: platformNumber => float = "platform"
type platformStyle = {android: Style.t, @as("default") default_: Style.t}
@module("#/alf") external platformStyle: platformStyle => Style.t = "platform"

let numberStyle = (key, value: float) => {
  let result = dict{}
  result->Dict.set(key, JsValue.toUnknown(value))
  Style.Object(result)
}

let stringStyle = (key, value: string) => {
  let result = dict{}
  result->Dict.set(key, JsValue.toUnknown(value))
  Style.Object(result)
}

@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"
@module("#/alf") @scope("atoms") external flexGrow: Style.t = "flex_grow"
@get external requiredSender: DmLexicon.message => DmLexicon.sender = "sender"
