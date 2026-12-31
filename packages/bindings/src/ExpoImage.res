module Thumbnail = {
  type source = {uri: Nullable.t<string>}

  type props = {
    source: source,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors?: bool,
    accessible?: bool,
    useAppleWebpCodec?: bool,
    blurRadius?: float,
    contentFit?: [#cover | #contain],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module StringSource = {
  type props = {
    onLoad?: unit => unit,
    onError?: unit => unit,
    source: string,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors?: bool,
    accessible?: bool,
    contentFit?: [#cover | #contain],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module TransitionImage = {
  type transition = {duration: float, effect: [#"cross-dissolve"]}

  type props = {
    source: string,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    transition: transition,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

type asset

module AccessibleAsset = {
  type props = {
    source: asset,
    accessibilityIgnoresInvertColors: bool,
    style: NativeStyle.t,
    alt: string,
    useAppleWebpCodec?: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

// Asset and string-source accessibility props, with codec selection present only
// on platforms whose image implementation uses it.
module AccessibleString = {
  type props = {
    source: option<string>,
    style: NativeStyle.t,
    alt: string,
    accessibilityIgnoresInvertColors: bool,
    useAppleWebpCodec?: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

@module("expo-image") @scope("Image")
external clearDiskCache: unit => promise<bool> = "clearDiskCache"

module IconImage = {
  type props = {source: asset, style: NativeStyle.t, accessibilityIgnoresInvertColors: bool}
  @module("expo-image") external make: React.component<props> = "Image"
}

module AssetWithCodec = {
  type props = {
    contentFit?: [#cover | #contain],
    source: asset,
    accessibilityIgnoresInvertColors: bool,
    style: NativeStyle.t,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

@val external requireAsset: string => asset = "require"

module AccessibleOptionalAsset = {
  type props = {
    source: option<asset>,
    accessibilityIgnoresInvertColors: bool,
    style: NativeStyle.t,
    alt: string,
    useAppleWebpCodec?: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module ContainAsset = {
  type props = {
    accessibilityIgnoresInvertColors: bool,
    source: asset,
    style: NativeStyle.t,
    contentFit: [#contain],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module Uri = {
  type source = {uri: string}

  type props = {
    source: source,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    accessibilityLabel?: string,
    accessibilityHint?: string,
    onLoadEnd?: unit => unit,
    contentFit?: [#cover],
    cachePolicy?: [#none | #memory | #disk | #"memory-disk"],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module Blurhash = {
  type source = {uri: string}
  type placeholder = {blurhash: string}

  type props = {
    accessibilityIgnoresInvertColors: bool,
    source: source,
    placeholder: placeholder,
    style: NativeStyle.t,
    contentFit: [#cover],
    placeholderContentFit: [#cover],
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module ErrorAware = {
  type props = {
    source: string,
    accessibilityIgnoresInvertColors: bool,
    transition: float,
    style: NativeStyle.t,
    contentFit: [#cover],
    onLoad: unit => unit,
    onError: unit => unit,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module CoverString = {
  type props = {
    source: string,
    contentFit: [#cover],
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module Favicon = {
  type source = {uri: string}

  type props = {
    source: source,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    onError: unit => unit,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

// URL-backed profile images retain native blur and accessibility props.
module ProfilePhoto = {
  type source = {uri: string}

  type props = {
    source: source,
    style: NativeStyle.t,
    testID?: string,
    contentFit?: [#cover],
    blurRadius?: float,
    accessible: bool,
    accessibilityIgnoresInvertColors: bool,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module Avatar = {
  type source = {uri: string}

  type props = {
    testID: string,
    style: NativeStyle.t,
    contentFit: [#cover],
    source: source,
    blurRadius: float,
    onLoad: option<unit => unit>,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module EditableAvatar = {
  type source = {uri: string}
  type props = {testID: string, style: NativeStyle.t, source: source, accessibilityRole: [#image]}
  @module("expo-image") external make: React.component<props> = "Image"
}

@module("expo-image") @scope("Image") external prefetch: array<string> => promise<bool> = "prefetch"

@module("expo-image") @scope("Image") external prefetchOne: string => promise<bool> = "prefetch"

module MediaThumbnail = {
  type source = {uri: string}

  type props = {
    source: source,
    alt: option<string>,
    style: NativeStyle.t,
    contentFit: [#cover],
    accessible: bool,
    accessibilityIgnoresInvertColors: bool,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

type loadSource = {width: float, height: float}
type loadEvent = {source: loadSource}

module SizedImage = {
  type props = {
    contentFit: [#contain | #cover],
    style: NativeStyle.t,
    source: string,
    accessible: bool,
    accessibilityIgnoresInvertColors: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    onLoad: loadEvent => unit,
    loading: [#lazy],
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module GridImage = {
  type source = {uri: string}

  type props = {
    source: source,
    style: NativeStyle.t,
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityIgnoresInvertColors: bool,
    onLoad: loadEvent => unit,
    loading: [#lazy],
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

@module("expo-image") @scope("Image")
external prefetchWithPolicy: (array<string>, [#memory | #disk | #"memory-disk"]) => promise<bool> =
  "prefetch"

module CarouselImage = {
  type source = {uri: string}

  type props = {
    source: source,
    contentFit: [#cover],
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityIgnoresInvertColors: bool,
    loading: [#eager | #lazy],
    style: NativeStyle.t,
    onLoad: loadEvent => unit,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module LightboxImage = {
  type source = {uri: string}

  type props = {
    source: source,
    alt: option<string>,
    style: NativeStyle.t,
    onLoad: unit => unit,
    contentFit: [#contain],
    accessibilityIgnoresInvertColors: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module ZoomImage = {
  type source = {uri: string}

  type props = {
    contentFit: [#contain],
    source: source,
    placeholderContentFit: [#contain],
    placeholder: source,
    accessibilityLabel: option<string>,
    accessibilityHint: string,
    onLoad: option<loadEvent => unit>,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    allowDownscaling: bool,
    cachePolicy: [#memory | #"memory-disk"],
    enableLiveTextInteraction?: bool,
    useAppleWebpCodec?: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

@module("expo-image") @scope("Image")
external clearMemoryCache: unit => promise<bool> = "clearMemoryCache"

module VideoBackground = {
  type source = {uri: option<string>}

  type props = {
    source: source,
    accessibilityIgnoresInvertColors: bool,
    style: NativeStyle.t,
    cachePolicy: [#"memory-disk"],
    children: React.element,
  }

  @module("expo-image") external make: React.component<props> = "ImageBackground"
}

module Animated = {
  type handle
  type source = {uri: option<string>}

  type props = {
    source: source,
    style: NativeStyle.t,
    ref: React.ref<Nullable.t<handle>>,
    autoplay: bool,
    contentFit: [#contain],
    accessibilityIgnoresInvertColors: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    cachePolicy: [#disk | #"memory-disk"],
  }

  @module("expo-image") external make: React.component<props> = "Image"
  @send external startAnimating: handle => promise<unit> = "startAnimating"
  @send external stopAnimating: handle => promise<unit> = "stopAnimating"
}

module LazyThumbnail = {
  type source = {uri: string}

  type props = {
    style: NativeStyle.t,
    source: source,
    accessibilityIgnoresInvertColors: bool,
    loading: [#lazy],
    contentFit?: [#cover],
    useAppleWebpCodec?: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

type contentOffset = {top: string, left: string}
@unboxed type contentPosition = | @as("center") Center | Offset(contentOffset)

module Artwork = {
  type props = {
    accessibilityIgnoresInvertColors: bool,
    source: asset,
    contentPosition: contentPosition,
    style: NativeStyle.t,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module OptionalThumbnail = {
  type source = {uri: string}

  type props = {
    source?: source,
    accessibilityIgnoresInvertColors: bool,
    accessibilityLabel?: string,
    accessibilityHint: string,
    blurRadius: float,
    style: NativeStyle.t,
    contentFit: [#cover],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module CapturePreview = {
  type errorEvent = {error: string}

  type props = {
    onDisplay: unit => unit,
    onError: errorEvent => unit,
    source: string,
    style: NativeStyle.t,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityIgnoresInvertColors: bool,
    cachePolicy: [#none],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module AssetBackground = {
  type props = {
    source: asset,
    style: NativeStyle.t,
    contentFit: [#cover | #contain],
    children: React.element,
  }

  @module("expo-image") external make: React.component<props> = "ImageBackground"
}

module LabeledAsset = {
  type props = {
    source: asset,
    style: NativeStyle.t,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityIgnoresInvertColors: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}
