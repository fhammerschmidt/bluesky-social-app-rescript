export function DebugFieldDisplay<
  T extends {debug?: {[x: string]: unknown}},
>(props: {subject: T}): React.ReactNode
