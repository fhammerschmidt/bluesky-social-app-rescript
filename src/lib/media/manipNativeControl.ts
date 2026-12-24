/**
 * Native raw catch boundaries retain arbitrary exception/rejection identity,
 * even when a value has a throwing RE_EXN_ID getter. Keep the actual nested
 * await structure while the ReScript callbacks supply app and SDK policy.
 */
interface AlbumPlan<Album> {
  download(uri: string): Promise<string>
  move(path: string): Promise<string>
  isAndroid(): boolean
  getAlbum(): Promise<Album | null>
  createAssetInAlbum(path: string, album: Album): Promise<unknown>
  createAlbum(path: string): Promise<unknown>
  createAsset(path: string): Promise<unknown>
  assetFailed(reason: unknown): void
  albumFailed(reason: unknown): void
  failed(reason: unknown): void
  cleanup(path: string): void
}

export function createSaveImage<Album>(plan: AlbumPlan<Album>) {
  return async ({uri}: {uri: string}): Promise<void> => {
    const downloadedPath = await plan.download(uri)
    const imagePath = await plan.move(downloadedPath)
    try {
      if (plan.isAndroid()) {
        const album = await plan.getAlbum()
        if (album) {
          try {
            await plan.createAssetInAlbum(imagePath, album)
          } catch (reason) {
            plan.assetFailed(reason)
            try {
              await plan.createAlbum(imagePath)
            } catch (reason2) {
              plan.albumFailed(reason2)
              await plan.createAsset(imagePath)
            }
          }
        } else {
          await plan.createAlbum(imagePath)
        }
      } else {
        await plan.createAsset(imagePath)
      }
    } catch (reason) {
      plan.failed(reason)
      throw reason
    } finally {
      plan.cleanup(imagePath)
    }
  }
}

interface DevicePlan<Directory> {
  isIos(): boolean
  shareTemp(filename: string, encoded: string, type: string): Promise<void>
  pickDirectory(): Promise<Directory>
  writeFile(
    directory: Directory,
    filename: string,
    encoded: string,
    type: string,
  ): Promise<void>
  failed(reason: unknown): boolean
}

export function createSaveToDevice<Directory>(plan: DevicePlan<Directory>) {
  return async (
    filename: string,
    encoded: string,
    type: string,
  ): Promise<boolean> => {
    try {
      if (plan.isIos()) {
        await plan.shareTemp(filename, encoded, type)
        return true
      } else {
        const directory = await plan.pickDirectory()
        await plan.writeFile(directory, filename, encoded, type)
        return true
      }
    } catch (reason) {
      return plan.failed(reason)
    }
  }
}
