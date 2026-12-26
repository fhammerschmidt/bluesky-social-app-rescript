export function usePrefetchPostInteractionSettings(input: {
  postUri: string
  rootPostUri: string
}): () => Promise<void>
