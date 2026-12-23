export function getUserDisplayName<
  T extends {displayName?: string; handle: string},
>(props: T): string
