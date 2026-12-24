// A lazily loaded mediabunny namespace, not a static import. The application
// supplies its tree-shaken subset of formats and constructors.
type module_
type source
type inputFormat
type input
type videoTrack
type audioTrack
type inputOptions = {source: source, formats: array<inputFormat>}
@get external inputFormats: module_ => array<inputFormat> = "INPUT_FORMATS"
@get external blobSource: module_ => JsObject.constructor<BrowserMedia.blob, source> = "BlobSource"
@get external inputConstructor: module_ => JsObject.constructor<inputOptions, input> = "Input"

let createInput = (module_, blob) => {
  let formats = inputFormats(module_)
  let blobSource = blobSource(module_)
  let inputConstructor = inputConstructor(module_)
  JsObject.construct(inputConstructor, [{source: JsObject.construct(blobSource, [blob]), formats}])
}

@send external primaryVideoTrack: input => promise<Nullable.t<videoTrack>> = "getPrimaryVideoTrack"
@send external primaryAudioTrack: input => promise<Nullable.t<audioTrack>> = "getPrimaryAudioTrack"
@send external dispose: input => unit = "dispose"
@send external computeDuration: input => promise<float> = "computeDuration"
@send external codec: videoTrack => promise<Nullable.t<string>> = "getCodec"
@send external codedWidth: videoTrack => promise<float> = "getCodedWidth"
@send external codedHeight: videoTrack => promise<float> = "getCodedHeight"
@send external rotation: videoTrack => promise<float> = "getRotation"
@send external hasHighDynamicRange: videoTrack => promise<bool> = "hasHighDynamicRange"
type packetStats = {averageBitrate: float, averagePacketRate: float}

@send
external computePacketStats: (videoTrack, float) => promise<packetStats> = "computePacketStats"

@get external displayWidth: videoTrack => float = "displayWidth"
@get external displayHeight: videoTrack => float = "displayHeight"

@send external canDecode: audioTrack => promise<bool> = "canDecode"
@get external audioCodec: audioTrack => Nullable.t<string> = "codec"
@get external numberOfChannels: audioTrack => float = "numberOfChannels"
@get external sampleRate: audioTrack => float = "sampleRate"

type videoCodec = [#avc | #hevc | #vp9 | #vp8 | #av1]
type audioEncodeCodec = [#aac | #opus | #vorbis]
type videoOptions = {width: float, height: float, bitrate: float}
type audioOptions = {numberOfChannels: float, sampleRate: float}

@get
external videoEncoder: module_ => (videoCodec, videoOptions) => promise<bool> = "canEncodeVideo"

@get
external audioEncoder: module_ => (audioEncodeCodec, audioOptions) => promise<bool> =
  "canEncodeAudio"

type target
type outputFormat
type output
type outputOptions = {format: outputFormat, target: target}
type conversionClass
type conversion

type conversionVideo = {
  codec: videoCodec,
  bitrate: float,
  width: float,
  height: float,
  fit: [#contain],
}

type conversionAudio = {codec: audioEncodeCodec}

type conversionOptions = {
  input: input,
  output: output,
  video: conversionVideo,
  audio: option<conversionAudio>,
}

@get external bufferTarget: module_ => JsObject.constructor<unit, target> = "BufferTarget"

@get
external mp4OutputFormat: module_ => JsObject.constructor<unit, outputFormat> = "Mp4OutputFormat"

@get
external webMOutputFormat: module_ => JsObject.constructor<unit, outputFormat> = "WebMOutputFormat"

@get external outputConstructor: module_ => JsObject.constructor<outputOptions, output> = "Output"
@get external conversionClass: module_ => conversionClass = "Conversion"
let createTarget = module_ => JsObject.construct(bufferTarget(module_), [])
let createMp4Format = module_ => JsObject.construct(mp4OutputFormat(module_), [])
let createWebMFormat = module_ => JsObject.construct(webMOutputFormat(module_), [])

let createOutput = (module_, format, target) =>
  JsObject.construct(outputConstructor(module_), [{format, target}])

@send external init: (conversionClass, conversionOptions) => promise<conversion> = "init"
@set external setProgress: (conversion, float => unit) => unit = "onProgress"
@send external execute: conversion => promise<unit> = "execute"
@send external cancel: conversion => promise<unit> = "cancel"
@get external buffer: target => Nullable.t<ArrayBuffer.t> = "buffer"
