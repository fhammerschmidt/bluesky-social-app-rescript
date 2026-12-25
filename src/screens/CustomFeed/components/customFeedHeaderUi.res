module Style = Bindings.NativeStyle
@get external likeUri: FeedSourceInfo.t => Nullable.t<string> = "likeUri"
@module("#/alf") @scope("atoms") external sticky: Style.t = "sticky"
@module("#/alf") @scope("atoms") external transitionAll: Style.t = "transition_all"

module SavedRecord: {
  let pin: (RescriptAtproto.SavedFeed.t, bool) => RescriptAtproto.SavedFeed.t
} = {
  external fields: RescriptAtproto.SavedFeed.t => dict<unknown> = "%identity"
  external asSaved: dict<unknown> => RescriptAtproto.SavedFeed.t = "%identity"

  let pin = (base, pinned) =>
    asSaved(dict{...fields(base), "pinned": Bindings.JsValue.toUnknown(pinned)})
}

module Center = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Center"
}

module Button = {
  type props = {
    label: string,
    size: [#small | #medium],
    shape: [#round | #square],
    color: [#secondary],
    variant: [#ghost],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RenderButton = {
  type props = {
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module MenuRoot = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module DialogHandle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module ShareSheet = {
  type subject = {
    @as("type") kind: [#feed],
    uri: string,
    authorDid: string,
    url: string,
    title: string,
  }

  type props = {control: BadgeUi.dialogControl, subject: subject}

  @module("#/components/ShareDialog/ShareSheet")
  external make: React.component<props> = "ShareSheet"
}
