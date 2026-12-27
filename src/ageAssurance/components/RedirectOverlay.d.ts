import {type ReactElement, type ReactNode} from 'react'
export type RedirectOverlayState = {
  result: 'success' | 'unknown'
  actorDid: string
}
export function parseRedirectOverlayState(state?: {
  result?: string
  actorDid?: string
}): RedirectOverlayState | undefined
export function useRedirectOverlayContext(): {
  isOpen: boolean
  open: (state: RedirectOverlayState) => void
  close: () => void
}
export function Provider(props: {children?: ReactNode}): ReactElement
export function RedirectOverlay(): ReactElement | null
