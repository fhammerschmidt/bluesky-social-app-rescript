type cancelRef = {onPressCancel: unit => unit}
let useComposerCancelRef: unit => React.ref<Null.t<cancelRef>>

type scrollOptions = {
  scrollViewRef: React.ref<Nullable.t<Bindings.Reanimated.scrollView>>,
  stickyBottom: bool,
}

type scrollTracker = {
  scrollHandler: Bindings.Reanimated.scrollHandler,
  onScrollViewContentSizeChange: (float, float) => unit,
  onScrollViewLayout: Bindings.NativeEvents.layoutEvent => unit,
  topBarAnimatedStyle: Bindings.NativeStyle.t,
  bottomBarAnimatedStyle: Bindings.NativeStyle.t,
}

let useScrollTracker: scrollOptions => scrollTracker
let useKeyboardVerticalOffset: unit => float
let isEmptyPost: ComposerDraftTypes.post => bool
let useHideKeyboardOnBackground: unit => unit

type navigation = {
  scrollViewRef: React.ref<Nullable.t<Bindings.Reanimated.scrollView>>,
  scrollIntoView: Bindings.NativeView.node => unit,
  scrollTracker: scrollTracker,
  keyboardVerticalOffset: float,
}

let useComposerScrollNavigation: (
  ComposerDraftTypes.state,
  React.ref<Nullable.t<ComposerTextInputUi.api>>,
  bool,
) => navigation
