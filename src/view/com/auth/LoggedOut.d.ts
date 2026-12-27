import {type ComponentType} from 'react'
export enum LoggedOutScreenState {
  S_LoginOrCreateAccount,
  S_Login,
  S_CreateAccount,
  S_StarterPack,
  S_GroupChatJoinRequest,
}
type LoggedOutProps = {onDismiss?: () => void}
export const LoggedOut: ComponentType<LoggedOutProps>
export const make: ComponentType<LoggedOutProps>
