import {type TextStyle} from 'react-native'

import {type Device} from '#/storage'
export type MutableTextStyle = {-readonly [K in keyof TextStyle]: TextStyle[K]}
export function computeFontScaleMultiplier(scale: Device['fontScale']): number
export function getFontScale(): Device['fontScale']
export function setFontScale(fontScale: Device['fontScale']): void
export function getFontFamily(): Device['fontFamily']
export function setFontFamily(fontFamily: Device['fontFamily']): void
export function applyFonts(
  style: MutableTextStyle,
  fontFamily: Device['fontFamily'],
): void
export {DO_NOT_USE} from '#/alf/util/unusedUseFonts'
