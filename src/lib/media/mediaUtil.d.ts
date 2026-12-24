export function extractDataUriMime(uri: string): string
export function getResizedDimensions(
  originalDims: {width: number; height: number},
  maxDimension: number,
): {width: number; height: number}
export function getDataUriSize(uri: string): number
export function isUriImage(uri: string): boolean
export function blobToDataUri(blob: Blob): Promise<string>
export type ImgproxyPreset =
  | 'default'
  | 'avatar_thumbnail'
  | 'avatar'
  | 'banner'
  | 'feed_fullsize'
  | 'feed_thumbnail'
  | 'download'
export function convertCdnPreset(uri: string, preset: ImgproxyPreset): string
