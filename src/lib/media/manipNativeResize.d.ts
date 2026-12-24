import {type PickerImage} from './pickerShared'
export interface DownloadAndResizeOpts {
  uri: string
  maxDimension: number
  maxSize: number
  timeout: number
}
export function compressIfNeeded(
  img: PickerImage,
  options: {maxDimension: number; maxSize: number},
): Promise<PickerImage>
export function downloadAndResize(
  options: DownloadAndResizeOpts,
): Promise<PickerImage | undefined>
export function downloadImage(
  uri: string,
  destName: string,
  timeout: number,
): Promise<string>
