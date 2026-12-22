// Temporary TypeScript boundary until the remaining callers move to ReScript.
export type QualityFit<Payload> = {
  quality: number
  size: number
  payload: Payload
}

export type QualitySearch<Payload> = {
  best: QualityFit<Payload> | null
  readonly maxBytes: number
  nextQuality(): number | null
  record(quality: number, size: number, payload: Payload): void
}

export function createQualitySearch<Payload>(
  maxBytes: number,
): QualitySearch<Payload>
