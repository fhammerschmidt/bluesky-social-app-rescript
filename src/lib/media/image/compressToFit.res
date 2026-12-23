module Compressor = Bindings.BlueskyImageCompressor
type logger
type metrics = {width: float, height: float, size: float, quality: float}
@module("#/logger") external logger: logger = "logger"
@send external debug: (logger, string, metrics) => unit = "debug"

let compressToFit = async (
  source: MediaImageTypes.imageMeta,
  options: MediaImageTypes.compressionOptions,
): MediaImageTypes.pickerImage => {
  let maxDimension = options->MediaImageTypes.maxDimension
  let maxSize = options->MediaImageTypes.maxSize
  let res = await Compressor.compressImage(source.path, {maxDimension, maxBytes: maxSize})
  logger->debug(
    "Compressed image",
    {width: res.width, height: res.height, size: res.size, quality: res.quality},
  )
  {
    path: await Cache.moveIfNecessary(res.uri),
    width: res.width,
    height: res.height,
    mime: "image/jpeg",
    size: res.size,
  }
}
