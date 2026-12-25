type focusProps = {
  tabIndex?: int,
  onFocus?: Bindings.NativeEvents.focusEvent => unit,
}

type props = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  style?: Bindings.NativeStyle.t,
  linkProps?: focusProps,
  onEmbedInteractionCallback?: unit => unit,
}

let \"SubscribeButton": React.component<props>
let make: React.component<props>
