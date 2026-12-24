import {type PickerImage} from './pickerShared'
import {type Dimensions} from './types'
export function compressIfNeeded(
  img: PickerImage,
  options: {maxDimension: number; maxSize: number},
): Promise<PickerImage>
export interface DownloadAndResizeOpts {
  uri: string
  maxDimension: number
  maxSize: number
  timeout: number
}
export function downloadAndResize(
  options: DownloadAndResizeOpts,
): Promise<PickerImage | undefined>
export function shareImageModal(options: {uri: string}): Promise<void>
export function saveImageToMediaLibrary(options: {uri: string}): Promise<void>
export function getImageDim(path: string): Promise<Dimensions>
export function saveBytesToDisk(
  filename: string,
  bytes: Uint8Array,
  type: string,
): Promise<boolean>
export function safeDelete(path: string): void
