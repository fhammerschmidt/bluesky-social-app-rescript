import {type PermissionResponse} from 'expo'
import {
  type Album as NativeAlbum,
  type Asset as NativeAsset,
  type GranularPermission,
} from 'expo-media-library'
export const Album: {
  create(
    name: string,
    assetRefs: string[] | NativeAsset[],
  ): Promise<NativeAlbum>
  get(title: string): Promise<NativeAlbum | null>
}
export const Asset: {
  create(filePath: string, album?: NativeAlbum): Promise<NativeAsset>
}
export function requestPermissionsAsync(
  writeOnly?: boolean,
  granularPermissions?: GranularPermission[],
): Promise<PermissionResponse>
export function usePermissions(options?: {
  get?: boolean
  writeOnly?: boolean
  granularPermissions?: GranularPermission[]
}): [
  PermissionResponse | null,
  () => Promise<PermissionResponse>,
  () => Promise<PermissionResponse>,
]
