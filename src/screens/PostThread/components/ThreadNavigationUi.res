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

@module("#/screens/PostThread/const") external treeIndent: float = "TREE_INDENT"
@module("#/screens/PostThread/const") external treeAviWidth: float = "TREE_AVI_WIDTH"

module RetryButton = {
  type props = {
    label: string,
    size: [#small],
    variant: [#solid],
    color: [#secondary_inverted],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RetryIcon = {
  type props = {icon: TEMPLATE.icon, position: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/lib/routes/links") external makeTopicLink: string => string = "makeTopicLink"

module TopicLink = {
  type props = {
    testID: string,
    to: string,
    label: string,
    style: NativeStyle.t,
    hoverStyle: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
