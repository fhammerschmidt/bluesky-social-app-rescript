export function useOpenLink(options?: {
  preferNativeApp?: boolean
}): (url: string, override?: boolean, shouldProxy?: boolean) => void
