type props = {
  contentHeight: float,
  image: Post.viewImage,
  index: int,
  imageCount: int,
  focusRef: Bindings.ReactRef.callback<unknown>,
  tabIndex: option<int>,
  onFocus: unit => unit,
  largeAltBadge: bool,
  onContainerRef: (int, Bindings.Reanimated.animatedRef, bool) => unit,
  onThumbDims: (int, Null.t<MediaUtil.dimensions>) => unit,
  onPress: option<unit => unit>,
  onPressIn: option<unit => unit>,
  onPreviewPress: option<unit => unit>,
}

let make: React.component<props>
