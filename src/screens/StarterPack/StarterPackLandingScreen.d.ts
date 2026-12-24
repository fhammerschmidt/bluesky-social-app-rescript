import {type ComponentType} from 'react'

import {type LoggedOutScreenState} from '#/view/com/auth/LoggedOut'

type AppClipMessage = {
  action: 'present' | 'store'
  keyToStoreAs?: string
  jsonToStore?: string
}
export function postAppClipMessage(message: AppClipMessage): void
export const LandingScreen: ComponentType<{
  setScreenState: (state: LoggedOutScreenState) => void
}>
export const AppClipOverlay: ComponentType<{
  visible: boolean
  setIsVisible: (visible: boolean) => void
}>
