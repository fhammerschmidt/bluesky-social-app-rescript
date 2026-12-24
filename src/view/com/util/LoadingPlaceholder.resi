@unboxed
type dimension =
  Number(float) | Text(string) | Animated(dict<unknown>) | @as(null) Null | @as(undefined) Undefined

type props = {width: dimension, height: dimension, style?: Bindings.NativeStyle.t}
type styleProps = {style: Bindings.NativeStyle.t}
let \"LoadingPlaceholder": React.component<props>
let make: React.component<props>
let \"NotificationLoadingPlaceholder": React.component<styleProps>
let \"ProfileCardLoadingPlaceholder": React.component<styleProps>
let \"NotificationFeedLoadingPlaceholder": React.component<unit>
type emptyProps = {}
let \"ProfileCardFeedLoadingPlaceholder": React.component<emptyProps>

module ProfileCardFeed: {
  let make: React.component<emptyProps>
}
