import {
  type Context as ReactContext,
  type PropsWithChildren,
  type ReactNode,
} from 'react'
import {type Theme, type ThemeName, utils as baseUtils} from '@bsky.app/alf'

import {type themes} from '#/alf/alfThemes'
import {
  contrastRatio,
  darken,
  lighten,
  rgbToHex,
} from '#/alf/util/colorGeneration'
import {type Device} from '#/storage'
export {type TextStyleProp, type Theme, type ViewStyleProp} from '@bsky.app/alf'
export {atoms} from '#/alf/atoms'
export * from '#/alf/breakpoints'
export * from '#/alf/fonts'
export * as tokens from '#/alf/tokens'
export * from '#/alf/util/flatten'
export * from '#/alf/util/platform'
export * from '#/alf/util/themeSelector'
export * from '#/alf/util/useGutters'
export const utils: typeof baseUtils & {
  rgbToHex: typeof rgbToHex
  lighten: typeof lighten
  darken: typeof darken
  contrastRatio: typeof contrastRatio
}
export type Alf = {
  themeName: ThemeName
  theme: Theme
  themes: typeof themes
  fonts: {
    scale: Device['fontScale']
    scaleMultiplier: number
    family: Device['fontFamily']
    setFontScale: (fontScale: Device['fontScale']) => void
    setFontFamily: (fontFamily: Device['fontFamily']) => void
  }
  flags: {}
}
export const Context: ReactContext<Alf>
export function ThemeProvider(
  props: PropsWithChildren<{
    theme: ThemeName
    themesOverride?: Partial<typeof themes>
  }>,
): ReactNode
export function useAlf(): Alf
export function useTheme(theme?: ThemeName): Theme
