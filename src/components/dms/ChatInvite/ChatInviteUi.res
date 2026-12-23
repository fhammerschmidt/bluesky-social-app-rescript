module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings
module Context = ChatInviteContext
module Ui = RescriptUi
type convo = {id: string, members: Nullable.t<array<Profile.view>>}
type viewer = {requestedAt: Nullable.t<string>}
type ownerViewer = {followedBy: Nullable.t<string>}

type preview = {
  code: string,
  convoId: string,
  name: string,
  owner: Profile.view,
  convo: Nullable.t<convo>,
  viewer: Nullable.t<viewer>,
  memberCount: float,
  memberLimit: float,
  requireApproval: bool,
  joinRule: string,
}

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external previewSchema: Lex.schema<preview> = "joinLinkPreviewView"

@get external ownerViewer: Profile.view => Nullable.t<ownerViewer> = "viewer"
@get external ownerHandle: Profile.view => string = "handle"

type session = {hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"
type previewData = {joinLinkPreviews: array<Context.preview>}
type queryProps = {codes: array<string>, hasSession: bool, initialData: option<previewData>}
type query = {data: Nullable.t<previewData>, error: Nullable.t<unknown>, isPending: bool}

@module("#/state/queries/join-links")
external useJoinLinkPreviewsQuery: queryProps => query = "useJoinLinkPreviewsQuery"

type navigation
type routeParams = {conversation: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external push: (navigation, [#MessagesConversation], routeParams) => unit = "push"
type joinParams = {code: string}

type dialogs = {
  groupChatJoinDialogControl: BadgeUi.dialogControl,
  setGroupChatJoinState: joinParams => unit,
}

@module("#/components/intents/IntentDialogs")
external useIntentDialogs: unit => dialogs = "useIntentDialogs"

@module("expo-clipboard") external copy: string => promise<unknown> = "setStringAsync"
type toastOptions = {@as("type") kind: [#success]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"
@module("#/lib/routes/links") external makeProfileLink: Profile.view => string = "makeProfileLink"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@module("#/alf") @scope("atoms") external text2xs: Style.t = "text_2xs"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"

module Text = {
  type props = {
    style: Style.t,
    emoji?: bool,
    numberOfLines?: float,
    allowFontScaling: bool,
    children: React.element,
  }

  @module("#/components/Typography") external make: React.component<props> = "Text"
}

module AvatarBubbles = {
  type props = {size: float, self: bool, profiles: array<Profile.view>, count: float}
  @module("#/components/AvatarBubbles") external make: React.component<props> = "AvatarBubbles"
}

@module("#/components/Link")
external inlineLinkText: React.component<dict<unknown>> = "InlineLinkText"

module Loader = {
  type props = {size: [#md], fill: string}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Button = {
  type props = {
    testID: string,
    onPress: unit => unit,
    label: string,
    accessibilityHint: string,
    size: [#medium],
    color: [#primary | #secondary],
    disabled: bool,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {allowFontScaling: bool, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}
