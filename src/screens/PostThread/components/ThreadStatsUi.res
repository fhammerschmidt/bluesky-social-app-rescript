module Link = {
  type props = {to: string, label: string, onPress: unit => unknown, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

@send
external likesMetric: (
  PostUi.analytics,
  @as(json`"post:likedBy:click"`) _,
  dict<unknown>,
) => unknown = "metric"
