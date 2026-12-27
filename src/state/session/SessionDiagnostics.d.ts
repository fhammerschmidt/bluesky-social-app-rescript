/** Session facts only, without account identifiers, credentials or token hashes. */
export type SessionFailureContext = {
  phase: 'initialization' | 'active'
  matchesCurrentSnapshot?: boolean
  /** Native persisted state is an in-memory cache, not a confirmed disk read. */
  matchesPersistedSnapshot?: boolean
}

export function createSessionDiagnostics(fetch: typeof globalThis.fetch): {
  fetch: typeof globalThis.fetch
  bind(bundle: object): void
}
export function reportSessionFailure(
  scope: object,
  context: SessionFailureContext,
): void
