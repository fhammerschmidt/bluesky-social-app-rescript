type compressedVideo = {
  uri: string,
  mimeType: string,
  size: float,
  bytes?: ArrayBuffer.t,
  passthroughReason?: VideoTelemetry.skipReason,
}
