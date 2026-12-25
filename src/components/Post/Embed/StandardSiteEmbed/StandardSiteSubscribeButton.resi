type focusProps = {
  tabIndex?: int,
  onFocus?: NativeEvents.focusEvent => unit,
}

type props = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  style?: NativeStyle.t,
  linkProps?: focusProps,
  onEmbedInteractionCallback?: unit => unit,
}

let \"SubscribeButton": React.component<props>
let make: React.component<props>
