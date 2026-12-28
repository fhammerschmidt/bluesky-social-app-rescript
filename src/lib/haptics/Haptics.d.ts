import type {ImpactFeedbackStyle, NotificationFeedbackType} from 'expo-haptics'

import type {AndroidHaptic} from './android'
export {type AndroidHaptic, resolveAndroidHaptic} from './android'
export type IOSHaptic =
  `${ImpactFeedbackStyle}` | `${NotificationFeedbackType}` | 'selection'
type Haptic = {ios?: IOSHaptic; android?: AndroidHaptic}
type IntentName =
  | 'tap'
  | 'confirm'
  | 'longPress'
  | 'toggleOn'
  | 'toggleOff'
  | 'selection'
  | 'threshold'
  | 'dragStart'
  | 'success'
  | 'error'
export const HAPTIC_INTENTS: Record<IntentName, Required<Haptic>>
export function useHaptics(): {
  tap(): void
  confirm(): void
  longPress(): void
  toggle(on: boolean): void
  selection(): void
  threshold(): void
  dragStart(): void
  success(): void
  error(): void
  platform(haptic: Haptic): void
}
