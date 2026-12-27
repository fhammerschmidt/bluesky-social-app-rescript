export function RQKEY(identifier: string): string[]
export function resolvePdsForIdentifier(
  identifier: string,
): Promise<{did: string; pdsUrl: string | null} | null>

export type HostingProviderState =
  | {status: 'idle'}
  | {status: 'email'}
  | {status: 'detecting'}
  | {status: 'detected'; pdsUrl: string}
  | {status: 'unresolved'}
  | {status: 'error'}
  | {status: 'overridden'; pdsUrl: string}

export function useHostingProvider(props: {
  identifier: string
  defaultService?: string
}): {
  state: HostingProviderState
  service: string
  override: (url: string) => void
  clearOverride: () => void
  resolveService: (
    currentIdentifier: string,
  ) => Promise<{service: string; did: string | null}>
}
