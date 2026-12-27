import {type AppStateStatus, type NativeEventSubscription} from 'react-native'
export type AppReturn = {readonly id: number; readonly timestamp: number}
export type AnyAppReturn = {
  readonly id: number
  readonly timestamp: number
  readonly timeAway: number
  readonly isSignificant: boolean
}
export const RETURN_MIN_TIME_AWAY: number
export function getCurrentState(): AppStateStatus
export function onAppStateChange(
  cb: (state: AppStateStatus) => void,
): NativeEventSubscription
export function useOnAppStateChange(cb: (state: AppStateStatus) => void): void
export function useAppState(): AppStateStatus
export function onAppReturnedFromBackground(
  cb: (appReturn: AppReturn) => void,
): {remove: () => void}
export function useOnAppReturnedFromBackground(
  cb: (appReturn: AppReturn) => void,
): void
export function onAnyAppReturn(cb: (appReturn: AnyAppReturn) => void): {
  remove: () => void
}
export function useOnAnyAppReturn(cb: (appReturn: AnyAppReturn) => void): void
