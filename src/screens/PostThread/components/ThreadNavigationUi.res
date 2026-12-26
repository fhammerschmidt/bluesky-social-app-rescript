@module("#/screens/PostThread/const") external outerSpace: float = "OUTER_SPACE"
@module("#/screens/PostThread/const") external linearAviWidth: float = "LINEAR_AVI_WIDTH"
@module("#/screens/PostThread/const") external replyLineWidth: float = "REPLY_LINE_WIDTH"

@send
external showOtherRepliesMetric: (
  PostUi.analytics,
  @as(json`"thread:click:showOtherReplies"`) _,
  dict<unknown>,
) => unknown = "metric"

module OtherRepliesButton = {
  type props = {
    onPress: unit => unit,
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module NavigationLink = {
  type props = {
    label: string,
    to: string,
    style: NativeStyle.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
