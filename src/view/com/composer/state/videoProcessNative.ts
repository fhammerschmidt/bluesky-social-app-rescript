// Native catches preserve arbitrary thrown JS values and the original await
// boundaries. Compression, dispatch, polling and error policy are supplied by
// typed application callbacks.
export function createVideoProcessor<
  Asset,
  Dispatch,
  Client,
  Url,
  Signal,
  I18n,
  Telemetry,
  Video,
  Job,
  Reply,
  Status,
  Selection,
>(
  prepare: (
    asset: Asset,
    dispatch: Dispatch,
    client: Client,
    url: Url,
    signal: Signal,
    i18n: I18n,
    telemetry: Telemetry,
  ) => {
    compress: () => Promise<Video>
    compressFailed: (reason: unknown) => void
    compressed: (video: Video) => void
    upload: (video: Video) => Promise<Job>
    uploadFailed: (reason: unknown) => void
    processing: (job: Job) => {
      aborted: () => boolean
      poll: () => () => Promise<Reply>
      readStatus: (reply: Reply) => Status
      statusRead: () => void
      inspect: (status: Status) => Selection | null | undefined
      failed: (
        status: Status | undefined,
        reason: unknown,
      ) => Promise<void> | undefined
      update: (status: Status, selection: Selection | null | undefined) => void
      more: (status: Status) => boolean
      wait: () => Promise<void>
    }
  },
) {
  return async function processVideo(
    asset: Asset,
    dispatch: Dispatch,
    client: Client,
    url: Url,
    signal: Signal,
    i18n: I18n,
    telemetry: Telemetry,
  ): Promise<void> {
    const plan = prepare(asset, dispatch, client, url, signal, i18n, telemetry)
    let video: Video
    try {
      video = await plan.compress()
    } catch (reason) {
      plan.compressFailed(reason)
      return
    }
    plan.compressed(video)
    let job: Job
    try {
      job = await plan.upload(video)
    } catch (reason) {
      plan.uploadFailed(reason)
      return
    }
    const processing = plan.processing(job)
    while (true) {
      if (processing.aborted()) return
      const poll = processing.poll()
      let status: Status | undefined
      let selection: Selection | undefined | null
      try {
        const reply = await poll()
        status = processing.readStatus(reply)
        processing.statusRead()
        selection = processing.inspect(status)
      } catch (reason) {
        const retry = processing.failed(status, reason)
        if (retry !== undefined) {
          await retry
          continue
        }
        return
      }
      processing.update(status, selection)
      if (processing.more(status)) {
        await processing.wait()
        continue
      }
      return
    }
  }
}
