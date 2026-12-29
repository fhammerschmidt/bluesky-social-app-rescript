import {type AndroidHaptics} from 'expo-haptics'
export type AndroidHaptic = `${AndroidHaptics}`
export function resolveAndroidHaptic(
  haptic: AndroidHaptic,
  apiLevel?: number,
): AndroidHaptic | null
