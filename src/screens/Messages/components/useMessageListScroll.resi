@tag("show")
type pill = | @as(false) Hidden({}) | @as(true) Showing({startContentOffset: float})

type args = {
  hasScrolled: bool,
  setHasScrolled: bool => unit,
  flatListRef: ProfileSectionUi.listRef,
  convoState: ConvoStateTypes.activeState,
  renderItems: array<GroupSystemMessages.item>,
}

type result = {
  newMessagesPill: pill,
  listOpacity: Reanimated.sharedValue<float>,
  footerOpacity: Reanimated.sharedValue<float>,
  inputHeightUI: Reanimated.sharedValue<float>,
  inputHeightJS: float,
  onInputLayout: NativeEvents.layoutEvent => unit,
  pendingSendScroll: React.ref<bool>,
  onContentSizeChange: (float, float) => unit,
  onStartReached: unit => unit,
  onScroll: Reanimated.scrollEvent => unit,
  scrollToEndOnPress: unit => unit,
}

let useMessageListScroll: args => result
