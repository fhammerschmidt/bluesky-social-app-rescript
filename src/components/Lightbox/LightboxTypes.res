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
