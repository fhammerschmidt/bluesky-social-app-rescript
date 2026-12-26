type value = SdkRichText.value

type props = {
  value: value,
  testID?: string,
  style?: NativeStyle.t,
  numberOfLines?: float,
  disableLinks?: bool,
  selectable?: bool,
  enableTags?: bool,
  authorHandle?: string,
  onLinkPress?: NativeEvents.linkPress,
  interactiveStyle?: NativeStyle.t,
  emojiMultiplier?: float,
  onLayout?: NativeEvents.layoutEvent => unit,
  onTextLayout?: NativeEvents.textLayoutEvent => unit,
  shouldProxyLinks?: bool,
  suffix?: React.element,
  suffixOffset?: float,
  disableMentionFacetValidation?: bool,
}

let make: React.component<props>
let \"RichText": React.component<props>
