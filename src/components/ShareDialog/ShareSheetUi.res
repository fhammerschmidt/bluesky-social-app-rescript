type subject = {
  @as("type") kind: [#post | #profile | #feed | #list],
  uri: string,
  authorDid: string,
  url: string,
  title: string,
  loggedInOnlyNotice?: string,
  chatEmbed?: string,
}

@obj
external postSubject: (
  ~\"type": [#post],
  ~uri: string,
  ~authorDid: string,
  ~url: string,
  ~title: string,
  ~loggedInOnlyNotice: Nullable.t<string>,
  ~chatEmbed: string,
) => subject = ""

type appearance

@module("#/components/ShareDialog/SharePlatformIcon")
external instagramAppearance: appearance = "INSTAGRAM_APPEARANCE"

type appTile = {
  id: string,
  label: string,
  accessibilityLabel?: string,
  appearance: appearance,
  before?: string,
  onPress: unit => unit,
}

type action = {
  id: string,
  label: string,
  accessibilityLabel?: string,
  icon: TEMPLATE.icon,
  active?: bool,
  stayOpen?: bool,
  onPress: unit => unit,
}

module Outer = {
  type props = {
    subject: subject,
    actions: array<action>,
    appTiles: array<appTile>,
    onShare: unit => unknown,
    onBeforeSendToChat: unit => unknown,
    children: React.element,
  }

  @module("#/components/ShareDialog/ShareSheet")
  external make: React.component<props> = "ShareSheetOuter"
}
