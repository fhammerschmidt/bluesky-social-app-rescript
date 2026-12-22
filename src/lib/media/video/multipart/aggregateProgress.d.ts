// Temporary TypeScript boundary until the remaining callers move to ReScript.
export function createProgressAggregator(
  totalBytes: number,
  setProgress: (progress: number) => void,
): (partNumber: number, bytesSent: number) => void
