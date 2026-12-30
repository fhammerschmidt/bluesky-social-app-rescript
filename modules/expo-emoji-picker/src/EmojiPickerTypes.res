type selectionEvent = {nativeEvent: {emoji: string}}

type props = {
  onEmojiSelected: string => unit,
  children?: React.element,
  style?: Bindings.NativeStyle.t,
  testID?: string,
  accessibilityLabel?: string,
}
