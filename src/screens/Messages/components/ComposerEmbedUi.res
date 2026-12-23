module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module RichText = Bindings.RichText
module Lex = LexiconBindings

@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
@module("#/alf") @scope("atoms") external mxSm: Style.t = "mx_sm"
@module("#/alf") @scope("atoms") external pyXs: Style.t = "py_xs"
@module("#/alf") @scope("atoms") external italic: Style.t = "italic"

@get
external borderContrastHigh: RescriptUi.themeAtoms => RescriptUi.colorAtom = "border_contrast_high"

let numericStyle = (name, value) => Style.Object(Dict.fromArray([(name, JsValue.toUnknown(value))]))

let transformStyle = (name, value) => Style.Object(
  dict{"transform": JsValue.toUnknown([Dict.fromArray([(name, value)])])},
)

@module("#/state/messages/convo")
external useConvoActive: unit => Util.convoState = "useConvoActive"

@get external relatedProfiles: Util.convoState => Util.relatedProfiles = "relatedProfiles"

type layoutPreset

@module("react-native") @scope(("LayoutAnimation", "Presets"))
external easeInEaseOut: layoutPreset = "easeInEaseOut"

@module("react-native") @scope("LayoutAnimation")
external configureNext: layoutPreset => unit = "configureNext"

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    hitSlop: RescriptUi.hitSlop,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let removeButtonStyle = () => Style.Array([
  RescriptUi.absolute,
  Style.Object(dict{"top": JsValue.toUnknown(10.0), "right": JsValue.toUnknown(8.0)}),
  RescriptUi.px2xs,
  transformStyle("translateY", -2.0),
])

type shareSource = [#recentChat | #chatSearch]
type routeParams = {embed: option<string>, embedSource: option<shareSource>}
type route = {params: routeParams}
type navigation
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external setParams: (navigation, routeParams) => unit = "setParams"

type post = {
  uri: string,
  author: Profile.view,
  indexedAt: string,
  record: unknown,
  embed: option<Lex.viewEmbed>,
}

type query = {data: option<post>, status: [#pending | #error | #success]}
@module("#/state/queries/post") external usePostQuery: string => query = "usePostQuery"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => option<Profile.options> = "useModerationOpts"

@module("@bsky/sdk/moderation")
external moderatePost: (post, Profile.options) => Profile.decision = "moderatePost"

@get external handle: Profile.view => string = "handle"

type record = {text: string, facets: option<array<RichText.facet>>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: Lex.schema<record> = "post"

@module("#/lib/routes/links")
external makePostLink: (Profile.view, [#post], string) => string = "makeProfileLink"

module Loader = {
  @module("#/components/Loader") external make: React.component<dict<unknown>> = "Loader"
}

module ContentHider = {
  type props = {modui: Profile.ui, children: React.element}

  @module("#/components/moderation/ContentHider")
  external make: React.component<props> = "ContentHider"
}

module PostAlerts = {
  type props = {post: post, modui: Profile.ui, style: Style.t}
  @module("#/components/moderation/PostAlerts") external make: React.component<props> = "PostAlerts"
}

module RichTextView = {
  type props = {
    enableTags: bool,
    testID: string,
    value: RichText.t,
    style: Style.t,
    authorHandle: string,
    numberOfLines: float,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module MediaEmbed = {
  type props = {embed: option<Lex.viewEmbed>, style: Style.t}
  @module("#/components/MediaPreview") external make: React.component<props> = "Embed"
}

module InviteRoot = {
  type props = {code: string, hasFixedHeight: bool, children: React.element}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Root"
}

module InviteLoading = {
  type props = {style: Style.t}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Loading"
}

module InviteUnavailable = {
  type props = {style: Style.t}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Unavailable"
}

module InviteCard = {
  type props = {size: [#small]}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Card"
}

type inviteStatus = {status: string}

@module("#/components/dms/ChatInvite")
external useChatInvite: unit => inviteStatus = "useChatInvite"

@get external successPost: query => post = "data"
