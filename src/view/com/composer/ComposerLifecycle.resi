type cancelRef = {onPressCancel: unit => unit}
let useComposerCancelRef: unit => React.ref<Null.t<cancelRef>>

type scrollOptions = {
  scrollViewRef: React.ref<Nullable.t<Reanimated.scrollView>>,
  stickyBottom: bool,
}

type scrollTracker = {
  scrollHandler: Reanimated.scrollHandler,
  onScrollViewContentSizeChange: (float, float) => unit,
  onScrollViewLayout: NativeEvents.layoutEvent => unit,
  topBarAnimatedStyle: NativeStyle.t,
  bottomBarAnimatedStyle: NativeStyle.t,
}

let useScrollTracker: scrollOptions => scrollTracker
let useKeyboardVerticalOffset: unit => float
let isEmptyPost: ComposerDraftTypes.post => bool
let useHideKeyboardOnBackground: unit => unit

type navigation = {
  scrollViewRef: React.ref<Nullable.t<Reanimated.scrollView>>,
  scrollIntoView: NativeView.node => unit,
  scrollTracker: scrollTracker,
  keyboardVerticalOffset: float,
}

let useComposerScrollNavigation: (
  ComposerDraftTypes.state,
  React.ref<Nullable.t<ComposerTextInputUi.api>>,
  bool,
) => navigation
