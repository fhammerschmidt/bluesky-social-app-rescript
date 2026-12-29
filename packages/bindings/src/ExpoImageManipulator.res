type context
type imageRef
type saveOptions = {format?: [#jpeg | #png | #webp], compress?: float, base64?: bool}
type imageResult = {uri: string, width: float, height: float, base64?: string}

@module("expo-image-manipulator") @scope("ImageManipulator")
external manipulate: string => context = "manipulate"

@send external renderAsync: context => promise<imageRef> = "renderAsync"
@send external saveAsync: (imageRef, Nullable.t<saveOptions>) => promise<imageResult> = "saveAsync"
@send external releaseContext: context => unit = "release"
@send external releaseImage: imageRef => unit = "release"

type dimensions = {width: float, height: float}
@send external resize: (context, dimensions) => context = "resize"

@module("expo-image-manipulator") @scope("SaveFormat")
external jpeg: [#jpeg | #png | #webp] = "JPEG"

@get external renderedHeight: imageRef => float = "height"
@get external renderedWidth: imageRef => float = "width"

type cropArea = {originX: float, originY: float, width: float, height: float}
@send external crop: (context, cropArea) => context = "crop"

@module("expo-image-manipulator") @scope("SaveFormat")
external png: [#jpeg | #png | #webp] = "PNG"
