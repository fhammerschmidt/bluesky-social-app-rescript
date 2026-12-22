// Temporary TypeScript boundary until the remaining callers move to ReScript.
export type AppQrContext =
  {type: 'post'; name: string; rkey: string} | {type: 'profile'; name: string}

export function getAppQrContext(
  routeName: string,
  params: object | undefined,
): AppQrContext | null
export function getAppQrUrl(context: AppQrContext): string
export function getAppQrOpenType(url: string): 'post' | 'profile' | null
export function getAppQrInstallType(referrer: string): 'post' | 'profile' | null
