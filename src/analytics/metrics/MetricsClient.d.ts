export class MetricsClient<M extends Record<string, unknown>> {
  maxBatchSize: number
  start(): void
  track<E extends keyof M>(
    event: E,
    payload: M[E],
    metadata?: Record<string, unknown>,
  ): void
  flush(): void
}
