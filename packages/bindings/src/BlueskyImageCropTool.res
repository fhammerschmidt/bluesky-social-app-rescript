type result = {path: string, mimeType: string, size: float, width: float, height: float}

// Native cropper options are open to retain caller extensions and spread order.
@module("@bsky.app/expo-image-crop-tool") @scope("default")
external openCropper: dict<unknown> => promise<result> = "openCropperAsync"
