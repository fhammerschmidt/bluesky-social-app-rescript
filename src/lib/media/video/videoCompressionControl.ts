// Preserve native raw catches and the existing probe/encode await boundaries.
export function createNativeCompressor<Asset, Options, Metadata, Result>(
  prepare: (
    asset: Asset,
    options?: Options,
  ) => {
    shouldProbe: () => boolean
    probe: () => Promise<Metadata>
    probed: (metadata: Metadata) => void
    probeFailed: (reason: unknown) => void
    choose: () =>
      | {kind: 'Skip'; value: Result}
      | {
          kind: 'Encode'
          run: () => Promise<Result>
          failed: (reason: unknown) => Result
        }
  },
) {
  return async function compressVideo(
    asset: Asset,
    options?: Options,
  ): Promise<Result> {
    const plan = prepare(asset, options)
    if (plan.shouldProbe()) {
      try {
        plan.probed(await plan.probe())
      } catch (reason) {
        plan.probeFailed(reason)
      }
    }
    const decision = plan.choose()
    if (decision.kind === 'Skip') return decision.value
    try {
      return await decision.run()
    } catch (reason) {
      return decision.failed(reason)
    }
  }
}
