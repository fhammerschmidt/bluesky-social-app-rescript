import {type ComponentType, type PropsWithChildren} from 'react'
type State = {showLoggedOut: boolean; requestedAccountSwitchTo?: string}
type Controls = {
  setShowLoggedOut: (show: boolean) => void
  requestSwitchToAccount: (props: {requestedAccount?: string}) => void
  clearRequestedAccount: () => void
}
export const Provider: ComponentType<PropsWithChildren<{}>>
export function useLoggedOutView(): State
export function useLoggedOutViewControls(): Controls
