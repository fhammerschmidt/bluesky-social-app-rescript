import {type GestureResponderEvent} from 'react-native'

import {type BottomSheetPopoverMode} from '../../../modules/bottom-sheet'
import {type DialogControlOpenOptions} from './types'
export function getDialogSourceViewTag(props: {
  popover?: BottomSheetPopoverMode
  nativeSourceViewTag?: number
  options?: DialogControlOpenOptions & Partial<GestureResponderEvent>
}): number | undefined
export function getNativeViewTag(target: unknown): number | undefined
