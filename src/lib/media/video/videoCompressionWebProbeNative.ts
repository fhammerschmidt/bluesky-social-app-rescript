// Native try/finally surrounds the same three awaited reads; disposing a
// failed or completed input must not add Promise turns or normalize rejection.
export function createMediaProbe<
  Blob,
  Module,
  MaybeVideo,
  Video,
  Audio,
  Stats,
  Result,
>(
  load: () => Promise<Module>,
  prepare: (
    module: Module,
    blob: Blob,
  ) => {
    video: () => Promise<MaybeVideo>
    requireVideo: (video: MaybeVideo) => Video
    audio: () => Promise<Audio>
    stats: (video: Video) => Promise<Stats>
    complete: (audio: Audio, stats: Stats) => Result
    dispose: () => void
  },
) {
  return async function probeWithMediaBunny(blob: Blob): Promise<Result> {
    const module = await load()
    const plan = prepare(module, blob)
    try {
      const video = plan.requireVideo(await plan.video())
      const audio = await plan.audio()
      const stats = await plan.stats(video)
      return plan.complete(audio, stats)
    } finally {
      plan.dispose()
    }
  }
}
