export class MultipartUploadError extends Error {
  constructor(
    message: string,
    public error?: string,
    public status?: number,
  ) {
    super(message)
    this.name = 'MultipartUploadError'
  }
}

/** Keep the original raw fetch catch and two awaits, without adding Promise
 * hops between the fetch, text read, and synchronous typed response policy. */
export function createMultipartRequest<Options, Result>(
  prepare: (options: Options) => {
    fetch: () => Promise<Response>
    onFetchError: (error: unknown) => never
    finish: (response: Response, text: string) => Result
  },
) {
  return async (options: Options): Promise<Result> => {
    const request = prepare(options)
    let response: Response
    try {
      response = await request.fetch()
    } catch (error) {
      return request.onFetchError(error)
    }
    const text = await response.text()
    return request.finish(response, text)
  }
}
