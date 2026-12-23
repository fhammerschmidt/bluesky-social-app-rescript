type context
type imageRef
type saveOptions = {base64?: bool, compress?: float, format?: [#jpeg | #png | #webp]}
type imageResult = {uri: string, width: float, height: float, base64?: string}

@module("expo-image-manipulator") @scope("ImageManipulator")
external manipulate: string => context = "manipulate"

@send external renderAsync: context => promise<imageRef> = "renderAsync"
@send external saveAsync: (imageRef, Nullable.t<saveOptions>) => promise<imageResult> = "saveAsync"
@send external releaseContext: context => unit = "release"
@send external releaseImage: imageRef => unit = "release"
