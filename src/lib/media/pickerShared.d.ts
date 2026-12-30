import {
  type ImagePickerOptions,
  type ImagePickerResult,
} from 'expo-image-picker'

import {type ImageMeta} from '#/state/ComposerImageState'
export type PickerImage = ImageMeta & {size: number}
export function openPicker(opts?: ImagePickerOptions): Promise<PickerImage[]>
export function openUnifiedPicker(options: {
  selectionCountRemaining: number
  videoMaxDurationMs?: number
}): Promise<ImagePickerResult>
