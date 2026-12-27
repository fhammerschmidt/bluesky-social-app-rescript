import {type ComponentType, type PropsWithChildren} from 'react'

import {type Schema} from '#/state/persisted/PersistedStore'
export const Provider: ComponentType<PropsWithChildren<{}>>
export function useThemePrefs(): {
  colorMode: Schema['colorMode']
  darkTheme: Schema['darkTheme']
}
export function useSetThemePrefs(): {
  setColorMode: (v: Schema['colorMode']) => void
  setDarkTheme: (v: Schema['darkTheme']) => void
}
