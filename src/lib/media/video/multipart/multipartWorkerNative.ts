/** Native async controls retain the original awaits and arbitrary rejection
 * reasons. Retry classification, abort policy, progress and I/O are typed
 * callbacks from the ReScript application. */
export function createPartRetry<Args, Result>(
  prepare: (args: Args) => {
    maxAttempts: number
    beforeAttempt: () => void
    attempt: () => Promise<Result>
    failed: (
      error: unknown,
      attempt: number,
    ) => {retry: boolean; wait?: Promise<void>}
  },
) {
  return async (args: Args): Promise<Result> => {
    const plan = prepare(args)
    let lastError: unknown
    for (let attempt = 1; attempt <= plan.maxAttempts; attempt++) {
      plan.beforeAttempt()
      try {
        return await plan.attempt()
      } catch (error) {
        lastError = error
        const decision = plan.failed(error, attempt)
        if (!decision.retry) throw error
        if (decision.wait !== undefined) await decision.wait
      }
    }
    throw lastError
  }
}

export async function awaitWorker(
  worker: Promise<void>,
  onError: () => void,
): Promise<void> {
  try {
    await worker
  } catch (error) {
    onError()
    throw error
  }
}

export function createUploadAttempt<Args, Result>(
  jobId: string,
  getToken: (refresh?: boolean) => Promise<string>,
  sendPart: (jobId: string, token: string, args: Args) => Promise<Result>,
  shouldRefresh: (error: unknown) => boolean,
  resetProgress: (args: Args) => void,
) {
  return async (args: Args) => {
    try {
      return await sendPart(jobId, await getToken(), args)
    } catch (error) {
      if (shouldRefresh(error)) {
        resetProgress(args)
        return await sendPart(jobId, await getToken(true), args)
      }
      throw error
    }
  }
}

/** Each retry's finally runs after its catch's backoff, even on rejection. */
export async function retryWithCleanup<Result>(
  maxAttempts: number,
  prepare: (attempt: number) => {
    run: () => Promise<Result>
    failed: (attempt: number) => Promise<void> | undefined
    cleanup: () => void
  },
): Promise<Result> {
  let lastError: unknown
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    const plan = prepare(attempt)
    try {
      return await plan.run()
    } catch (error) {
      lastError = error
      const wait = plan.failed(attempt)
      if (wait !== undefined) await wait
    } finally {
      plan.cleanup()
    }
  }
  throw lastError
}
