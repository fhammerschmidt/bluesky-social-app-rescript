export function saveMediaToLocal(
  localRefPath: string,
  sourcePath: string,
): Promise<void>
export function loadMediaFromLocal(localRefPath: string): Promise<string>
export function deleteMediaFromLocal(localRefPath: string): Promise<void>
export function mediaExists(localRefPath: string): boolean
export function ensureMediaCachePopulated(): Promise<void>
export function clearMediaCache(): void
export function revokeMediaUrl(url: string): void
export function revokeAllMediaUrls(): void
