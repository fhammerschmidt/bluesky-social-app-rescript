export type CompressedImage = {
  /** file:// URI of the JPEG, in the app cache directory. */
  uri: string
  width: number
  height: number
  size: number
  quality: number
}
export function compressImage(
  uri: string,
  options: {maxDimension: number; maxBytes: number},
): Promise<CompressedImage>
