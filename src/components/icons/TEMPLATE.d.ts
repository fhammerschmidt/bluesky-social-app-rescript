import {type ForwardRefExoticComponent, type RefAttributes} from 'react'
import type Svg from 'react-native-svg'

import {type Props} from '#/components/icons/common'
import {type NanoGlyphName} from '#/components/icons/glyphMaps'

export type IconWithSvgMeta = ForwardRefExoticComponent<
  Props & RefAttributes<Svg>
> & {
  svgPaths: string[]
  svgViewBox: string
  svgStrokeWidth: number
  /**
   * The icon's glyph, and native symbol, name. Native only, and only set on
   * icons that render as glyphs. See `withNanoGlyph`.
   */
  glyph?: NanoGlyphName
}

export const IconTemplate_Stroke2_Corner0_Rounded: ForwardRefExoticComponent<
  Props & RefAttributes<Svg>
>
export function createSinglePathSVG(options: {
  path: string
  viewBox?: string
  strokeWidth?: number
  strokeLinecap?: 'butt' | 'round' | 'square'
  strokeLinejoin?: 'miter' | 'round' | 'bevel'
  glyph?: NanoGlyphName
}): IconWithSvgMeta
export function createMultiPathSVG(options: {
  paths: string[]
  viewBox?: string
}): IconWithSvgMeta

type GeneratedSVGElement = {
  type: 'circle' | 'path' | 'rect'
  fill?: string
  stroke?: string
  strokeWidth?: number
  strokeLinecap?: 'butt' | 'round' | 'square'
  strokeLinejoin?: 'bevel' | 'miter' | 'round'
} & (
  | {
      type: 'path'
      d: string
      fillRule?: 'evenodd' | 'nonzero'
      clipRule?: 'evenodd' | 'nonzero'
    }
  | {type: 'circle'; cx: number; cy: number; r: number}
  | {
      type: 'rect'
      x: number
      y: number
      width: number
      height: number
      rx?: number
      ry?: number
    }
)

export function createSVG(options: {
  elements: GeneratedSVGElement[]
  viewBox: string
  glyph?: NanoGlyphName
}): IconWithSvgMeta
