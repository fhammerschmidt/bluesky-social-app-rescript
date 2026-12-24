import {type ImagePickerOptions} from 'expo-image-picker'
import {type OpenCropperOptions} from '@bsky.app/expo-image-crop-tool'

import {type PickerImage} from './pickerShared'
export {
  openPicker,
  openUnifiedPicker,
  type PickerImage as RNImage,
} from './pickerShared'
export function openCamera(
  options: ImagePickerOptions,
): Promise<PickerImage | undefined>
export function openCropper(options: OpenCropperOptions): Promise<PickerImage>
