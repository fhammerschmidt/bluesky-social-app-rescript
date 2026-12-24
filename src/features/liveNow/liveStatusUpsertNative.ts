/** Keep the conditional two-await raw thumbnail catch and subsequent retry
 * await in one native continuation, exactly as in the original mutation. */
export function createLiveStatusMutation<Account, Image, Blob, Result>(
  requireAccount: () => Account,
  hasThumbnail: () => boolean,
  thumbnail: () => Promise<Image | undefined>,
  upload: (image: Image) => Promise<{blob: Blob}>,
  onError: (error: unknown) => void,
  prepare: (
    account: Account,
    thumb: Blob | undefined,
  ) => {
    upsert: () => Promise<void>
    result: () => Result
  },
) {
  return async () => {
    const account = requireAccount()
    let thumb: Blob | undefined
    if (hasThumbnail()) {
      try {
        const image = await thumbnail()
        if (image) thumb = (await upload(image)).blob
      } catch (error) {
        onError(error)
      }
    }
    const continuation = prepare(account, thumb)
    await continuation.upsert()
    return continuation.result()
  }
}
