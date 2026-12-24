/** Native async control keeps extraction and raw catch/finally in the same
 * continuation as the original fetch and JSON awaits. All request policy and
 * result construction live in typed ReScript callbacks. */
type Plan<Result, Body> =
  | {kind: 'Immediate'; value: Result}
  | {
      kind: 'Request'
      fetch: () => Promise<Response>
      inspect: (response: Response) => {value: Result} | undefined
      finish: (body: Body) => Result
      onError: (error: unknown) => Result
      cleanup: () => void
    }

export function createLinkRequest<Result, Body>(
  prepare: (
    url: string,
    timeout: number,
    onFetchStart?: () => void,
  ) => Plan<Result, Body>,
) {
  return async function (
    url: string,
    timeout = 15e3,
    onFetchStart?: () => void,
  ): Promise<Result> {
    const plan = prepare(url, timeout, onFetchStart)
    if (plan.kind === 'Immediate') return plan.value
    try {
      const response = await plan.fetch()
      const inspected = plan.inspect(response)
      if (inspected !== undefined) return inspected.value
      return plan.finish((await response.json()) as Body)
    } catch (error) {
      return plan.onError(error)
    } finally {
      plan.cleanup()
    }
  }
}
