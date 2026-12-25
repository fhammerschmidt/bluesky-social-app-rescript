type imageSource = {
  uri: string,
  thumbUri: string,
  alt: option<string>,
  dimensions: Null.t<MediaUtil.dimensions>,
  thumbRect: Null.t<Bindings.Reanimated.measuredDimensions>,
  thumbRef: Nullable.t<Bindings.Reanimated.animatedRef>,
  thumbDimensions: Null.t<MediaUtil.dimensions>,
  thumbBorderRadius: option<float>,
  @as("type") type_: [#image | #"circle-avi" | #"rect-avi"],
}

type postContext = {
  postUri: string,
  postAuthorDid: string,
  feedDescriptor: option<string>,
}

type metricsContext = {
  layout: [#single | #grid | #carousel],
  postUri: string,
  postAuthorDid: string,
  feedDescriptor: option<string>,
}

type openLightbox = {
  images: array<imageSource>,
  index: int,
  metricsContext: option<metricsContext>,
  onIndexChange: option<int => unit>,
}

type lightbox = {
  id: string,
  images: array<imageSource>,
  index: int,
  metricsContext: option<metricsContext>,
  onIndexChange: option<int => unit>,
}

// Missing carousel refs are observably undefined at the native call boundary.
type imagePress = (
  int,
  array<Nullable.t<Bindings.Reanimated.animatedRef>>,
  array<Null.t<MediaUtil.dimensions>>,
  option<int => unit>,
) => unit

// Native callers may omit the optional fourth callback argument altogether.
type imagePressNoScroll = (
  int,
  array<Nullable.t<Bindings.Reanimated.animatedRef>>,
  array<Null.t<MediaUtil.dimensions>>,
) => unit

external withoutScroll: imagePress => imagePressNoScroll = "%identity"

type transforms = {
  scaleAndMoveTransform: array<dict<float>>,
  cropFrameTransform: array<dict<float>>,
  cropContentTransform: array<dict<float>>,
  borderRadius: float,
  isResting: bool,
  isHidden: bool,
}

type itemProps = {
  imageSrc: imageSource,
  onRequestClose: unit => unit,
  onTap: unit => unit,
  onZoom: bool => unit,
  onLoad: MediaUtil.dimensions => unit,
  isScrollViewBeingDragged: bool,
  showControls: bool,
  measureSafeArea: unit => Bindings.NativeSafeArea.frame,
  imageAspect: Nullable.t<float>,
  imageDimensions: Nullable.t<MediaUtil.dimensions>,
  dismissSwipePan: Bindings.GestureHandler.panGesture,
  transforms: Bindings.Reanimated.derivedValue<transforms>,
}
