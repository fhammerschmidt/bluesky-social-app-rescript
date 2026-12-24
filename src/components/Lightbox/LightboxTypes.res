type imageSource = {
  uri: string,
  dimensions: Null.t<MediaUtil.dimensions>,
  thumbUri: string,
  thumbDimensions: Null.t<MediaUtil.dimensions>,
  thumbRect: Null.t<Bindings.Reanimated.measuredDimensions>,
  thumbRef: Nullable.t<Bindings.Reanimated.animatedRef>,
  thumbBorderRadius?: float,
  alt?: string,
  @as("type") type_: [#image | #"circle-avi" | #"rect-avi"],
}

type metricsContext = {
  layout: [#single | #grid | #carousel],
  postUri: string,
  postAuthorDid: string,
  feedDescriptor?: string,
}

type openLightbox = {
  images: array<imageSource>,
  index: int,
  metricsContext?: metricsContext,
  onIndexChange?: int => unit,
}

type lightbox = {
  id: string,
  images: array<imageSource>,
  index: int,
  metricsContext?: metricsContext,
  onIndexChange?: int => unit,
}
