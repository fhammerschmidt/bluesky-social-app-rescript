/** Preserve the public JavaScript class identity used by instanceof callers. */
export class EmbeddingDisabledError extends Error {
  constructor() {
    super('Embedding is disabled for this record')
  }
}

/** Native try/finally keeps cleanup in the same continuation as the result,
 * without adding an await after the synchronous finish action.
 */
export async function resolveExternalNative<Meta, Thumb, Result>(
  getMeta: () => Promise<Meta>,
  getThumb: (meta: Meta) => Promise<Thumb | undefined> | undefined,
  finish: (meta: Meta, thumb: Thumb | undefined) => Result,
  cleanup: () => void,
): Promise<Result> {
  try {
    const meta = await getMeta()
    const pending = getThumb(meta)
    const thumb = pending ? await pending : undefined
    return finish(meta, thumb)
  } finally {
    cleanup()
  }
}
