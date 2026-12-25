type themeColors = {custom: bool, accent: string, accentForeground: string}

type primaryLinkProps = {
  ref?: Bindings.ReactRef.t<Bindings.NativeView.node>,
  tabIndex?: int,
  onFocus?: Bindings.NativeEvents.focusEvent => unit,
}

type cardProps = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  onPress?: unit => unit,
  onLongPress?: unit => unit,
  themeColors: themeColors,
  style?: Bindings.NativeStyle.t,
  linkProps?: primaryLinkProps,
  onEmbedInteractionCallback?: unit => unit,
  hideSubscribe?: bool,
}

type footerProps = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  themeColors: themeColors,
  onPress?: unit => unit,
  onLongPress?: unit => unit,
  interactedOuter?: bool,
  onEmbedInteractionCallback?: unit => unit,
}

let \"PublicationCard": React.component<cardProps>
let \"PublicationFooter": React.component<footerProps>

module Card: {
  let make: React.component<cardProps>
}

module Footer: {
  let make: React.component<footerProps>
}
