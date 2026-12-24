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

/** Retain the original native nested transfer catch and outer finally; all
 * reservation, progress, reader, and recovery policy is in typed callbacks. */
export function createSessionUpload<Options, Session, Transfer, Result>(
  prepare: (options: Options) => {
    tokenProvider: {get: (forceRefresh?: boolean) => Promise<string>}
    start: (token: string) => Promise<Session>
    register: (session: Session) => {
      run: () => Promise<Transfer>
      checkAbort: () => void
      recover: (token: string, reason: unknown) => Promise<Result>
      finish: () => Promise<Result>
      cleanup: () => void
    }
  },
) {
  return async (options: Options): Promise<Result> => {
    const prelude = prepare(options)
    const token = await prelude.tokenProvider.get()
    const session = await prelude.start(token)
    const plan = prelude.register(session)
    try {
      try {
        await plan.run()
      } catch (reason) {
        plan.checkAbort()
        return await plan.recover(await prelude.tokenProvider.get(), reason)
      }
      return await plan.finish()
    } finally {
      plan.cleanup()
    }
  }
}

/** Native control for the two nested raw-error recoveries. The service-state
 * decisions, retry counter, delays and token policy are typed application code. */
export function createFinishRecovery<Options, Status, Result>(
  prepare: (options: Options) => {
    checkAbort: () => void
    getToken: () => Promise<string>
    tokenReady: () => void
    finish: (token: string) => Promise<Status>
    jobStatus: (status: Status) => Result
    status: (token: string) => Promise<Status>
    inspect: (
      status: Status,
    ) =>
      | {kind: 'Completed'; value: Result}
      | {kind: 'Created'; resend: () => Promise<boolean>}
      | {kind: 'Finishing'; wait: () => Promise<void>}
    afterResend: (resent: boolean) => {retry: boolean; wait?: Promise<void>}
    recover: (token: string, error: unknown) => Promise<Result>
  },
) {
  return async (options: Options): Promise<Result> => {
    const plan = prepare(options)
    while (true) {
      plan.checkAbort()
      const token = await plan.getToken()
      plan.tokenReady()
      try {
        return plan.jobStatus(await plan.finish(token))
      } catch (finishError) {
        plan.checkAbort()
        const status = await plan.status(token)
        const action = plan.inspect(status)
        if (action.kind === 'Completed') return action.value
        if (action.kind === 'Finishing') {
          await action.wait()
          continue
        }
        let resent: boolean
        try {
          resent = await action.resend()
        } catch (reason) {
          plan.checkAbort()
          return await plan.recover(token, reason)
        }
        const decision = plan.afterResend(resent)
        if (!decision.retry) return await plan.recover(token, finishError)
        if (decision.wait !== undefined) await decision.wait
      }
    }
  }
}
