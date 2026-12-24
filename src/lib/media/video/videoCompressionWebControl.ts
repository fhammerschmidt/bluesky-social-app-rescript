// Native sequence of awaits/catches. Decision, formatting, and cleanup policy
// are provided as typed callbacks, preserving original rejection identity.
export function createWebCompressor<
  Asset,
  Options,
  Blob,
  Response,
  Metadata,
  Reason,
  Bytes,
  Result,
>(
  prepare: (
    asset: Asset,
    options?: Options,
  ) => {
    file: () => Blob | null | undefined
    fetch: () => Promise<Response>
    readBlob: (response: Response) => Promise<Blob>
    loaded: (blob: Blob) => {
      shouldProbe: () => boolean
      probe: () => Promise<Metadata>
      probed: (metadata: Metadata) => void
      probeFailed: (error: unknown) => void
      choose: () =>
        | {kind: 'Skip'; reason: Reason}
        | {
            kind: 'Encode'
            run: () => Promise<Result>
            failed: (error: unknown) => Reason
          }
      fallback: (reason: Reason) => {
        bytes: () => Promise<Bytes>
        complete: (bytes: Bytes) => Result
      }
    }
  },
) {
  return async function compressVideo(
    asset: Asset,
    options?: Options,
  ): Promise<Result> {
    const plan = prepare(asset, options)
    const blob = plan.file() ?? (await plan.readBlob(await plan.fetch()))
    const loaded = plan.loaded(blob)
    if (loaded.shouldProbe()) {
      try {
        loaded.probed(await loaded.probe())
      } catch (reason) {
        loaded.probeFailed(reason)
      }
    }
    const decision = loaded.choose()
    let reason: Reason
    if (decision.kind === 'Skip') {
      reason = decision.reason
    } else {
      try {
        return await decision.run()
      } catch (error) {
        reason = decision.failed(error)
      }
    }
    const fallback = loaded.fallback(reason)
    return fallback.complete(await fallback.bytes())
  }
}

// Native sequence keeps disposal in the original finally after execute only.
export function createWebEncoder<
  Blob,
  Options,
  Module,
  MaybeVideo,
  Video,
  Audio,
  Dimensions,
  MaybeCodec,
  Codec,
  AudioCodec,
  Conversion,
  Result,
>(
  load: () => Promise<Module>,
  prepare: (
    blob: Blob,
    uri: string,
    options: Options,
  ) => (module: Module) => {
    video: () => Promise<MaybeVideo>
    requireVideo: (video: MaybeVideo) => Video
    audio: () => Promise<Audio>
    dimensions: (video: Video, audio: Audio) => Dimensions
    videoCodec: (dimensions: Dimensions) => Promise<MaybeCodec>
    requireCodec: (codec: MaybeCodec) => Codec
    audioCodec: (audio: Audio, codec: Codec) => Promise<AudioCodec>
    conversion: (
      dimensions: Dimensions,
      audio: Audio,
      codec: Codec,
      audioCodec: AudioCodec,
    ) => {
      init: () => Promise<Conversion>
      configure: (conversion: Conversion) => {
        run: () => Promise<void>
        complete: () => Result
      }
    }
    dispose: () => void
  },
) {
  return async function doCompression(
    blob: Blob,
    uri: string,
    options: Options,
  ): Promise<Result> {
    const prepared = prepare(blob, uri, options)
    const plan = prepared(await load())
    const video = plan.requireVideo(await plan.video())
    const audio = await plan.audio()
    const dimensions = plan.dimensions(video, audio)
    const codec = plan.requireCodec(await plan.videoCodec(dimensions))
    const audioCodec = await plan.audioCodec(audio, codec)
    const conversionPlan = plan.conversion(dimensions, audio, codec, audioCodec)
    const conversion = await conversionPlan.init()
    const execution = conversionPlan.configure(conversion)
    try {
      await execution.run()
    } finally {
      plan.dispose()
    }
    return execution.complete()
  }
}
