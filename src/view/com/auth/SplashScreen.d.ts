import {type ComponentType} from 'react'
type SplashScreenProps = {
  onDismiss?: () => void
  onPressSignin: () => void
  onPressCreateAccount: () => void
}
export const SplashScreen: ComponentType<SplashScreenProps>
export const make: ComponentType<SplashScreenProps>
