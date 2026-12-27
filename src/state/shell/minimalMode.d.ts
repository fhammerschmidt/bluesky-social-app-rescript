import {type ComponentType, type PropsWithChildren} from 'react'
import {type SharedValue} from 'react-native-reanimated'
export const Provider: ComponentType<PropsWithChildren<{}>>
export function useMinimalShellMode(): {footerMode: SharedValue<number>}
export function useMinimalShellModeSetters(): {add(): void; subtract(): void}
export function useEnableMinimalShellMode(props?: {enabled: boolean}): void
export function useEnableMinimalShellModeForScreen(props?: {
  enabled: boolean
}): void
