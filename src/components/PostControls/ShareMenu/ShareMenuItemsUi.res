type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type chatParams = {conversation: string, embed: string, embedSource: [#chatSearch]}
@send external navigateChat: (navigation, [#MessagesConversation], chatParams) => unit = "navigate"
@module("#/env") external isWeb: bool = "IS_WEB"

type uriMetricData = {uri: string}
type authorMetricData = {uri: string, authorDid: string}
type pressMetricData = {uri: string, authorDid: string, entryPoint: [#ShareMenu], os: string}

type resultMetricData = {
  uri: string,
  authorDid: string,
  entryPoint: [#ShareMenu],
  status: [#shared | #dismissed | #failed],
}

@send
external uriMetric: (
  PostUi.analytics,
  [#"share:press:copyLink" | #"share:press:embed"],
  uriMetricData,
) => unknown = "metric"

@send
external authorMetric: (
  PostUi.analytics,
  [#"share:press:dmSelected" | #"share:press:openDmSearch"],
  authorMetricData,
) => unknown = "metric"

@send
external pressMetric: (PostUi.analytics, [#"share:press:nativeShare"], pressMetricData) => unknown =
  "metric"

@send
external resultMetric: (
  PostUi.analytics,
  [#"share:nativeShare:result"],
  resultMetricData,
) => unknown = "metric"

module ItemIcon = {
  type props = {icon: TEMPLATE.icon, position: [#right]}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}

module LabelText = {
  type props = {style: NativeStyle.t, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "LabelText"
}

module EmbedDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    postCid: string,
    postUri: string,
    record: PostPresentationUi.postRecord,
    postAuthor: ProfileModeration.view,
    timestamp: string,
  }

  @module("#/components/dialogs/Embed") external make: React.component<props> = "EmbedDialog"
}
