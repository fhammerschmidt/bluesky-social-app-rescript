module Style = Bindings.NativeStyle

@get external cid: FeedSourceInfo.t => string = "cid"
@get external view: FeedSourceInfo.t => Nullable.t<RescriptAtproto.FeedView.t> = "view"
@get external description: FeedSourceInfo.t => Bindings.RichText.t = "description"
@get external route: FeedSourceInfo.t => FeedSourceInfo.route = "route"

@module("#/lib/routes/links")
external makeLikedByLink: (string, string, [#"liked-by"]) => string = "makeCustomFeedLink"

@module("#/alf") @scope("atoms") external leadingRelaxed: Style.t = "leading_relaxed"

module UserAvatar = {
  type props = {@as("type") kind: [#algo], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module Button = {
  type props = {
    label: string,
    size: [#small],
    color: [#primary | #secondary],
    variant?: [#ghost | #solid],
    shape?: [#round],
    disabled?: bool,
    style?: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#lg], position?: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module FeedReportSubject: {
  let make: RescriptAtproto.FeedView.t => dict<unknown>
} = {
  external fields: RescriptAtproto.FeedView.t => dict<unknown> = "%identity"

  let make = view =>
    dict{...fields(view), "$type": Bindings.JsValue.toUnknown("app.bsky.feed.defs#generatorView")}
}
