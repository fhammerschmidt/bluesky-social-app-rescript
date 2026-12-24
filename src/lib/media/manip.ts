import uuid from 'react-native-uuid'
import {Directory, EncodingType} from 'expo-file-system'
import {SaveFormat} from 'expo-image-manipulator'
import * as Sharing from 'expo-sharing'

import {isCancelledError} from '#/lib/strings/errors'
import {logger} from '#/logger'
import {IS_ANDROID, IS_IOS} from '#/env'
import {renderImage} from './imageManipulator'
import {
  moveToPermanentPath,
  prepareShareDirectory,
  safeDelete,
  withTempFile,
} from './manipNativeFile'
import {downloadImage} from './manipNativeResize'
import {Album, Asset} from './mediaLibrary'
import {convertCdnPreset} from './mediaUtil'
export {getImageDim, safeDelete} from './manipNativeFile'
export {
  compressIfNeeded,
  downloadAndResize,
  type DownloadAndResizeOpts,
} from './manipNativeResize'

export async function shareImageModal({uri}: {uri: string}) {
  if (!(await Sharing.isAvailableAsync())) {
    // TODO might need to give an error to the user in this case -prf
    return
  }

  const shareDirectory = prepareShareDirectory()
  const downloadedPath = await downloadImage(uri, String(uuid.v4()), 15e3)
  let jpegUri: string | undefined
  let imagePath: string | undefined
  let didShare = false

  try {
    const jpeg = await renderImage(downloadedPath, undefined, {
      format: SaveFormat.JPEG,
      compress: 1.0,
    })
    jpegUri = jpeg.uri
    imagePath = await moveToPermanentPath(jpegUri, '.jpg', shareDirectory)
    await Sharing.shareAsync(imagePath, {
      mimeType: 'image/jpeg',
      UTI: 'image/jpeg',
    })
    didShare = true
  } finally {
    safeDelete(downloadedPath)
    if (jpegUri) safeDelete(jpegUri)
    if (imagePath && !didShare) safeDelete(imagePath)
  }
}

const ALBUM_NAME = 'Bluesky'

/**
 * Saves an image to the user's device. Uses the CDN's `download` preset
 * which uses the JPEG version with the Content-Disposition header set to
 * `attachment; filename=<filename>`. On native this saves to the media library;
 * on web it triggers a browser download.
 */
export async function saveImageToMediaLibrary({uri}: {uri: string}) {
  const downloadUri = convertCdnPreset(uri, 'download')
  const downloadedPath = await downloadImage(
    downloadUri,
    String(uuid.v4()),
    20e3,
  )
  const imagePath = await moveToPermanentPath(downloadedPath, '.jpg')

  // save
  try {
    if (IS_ANDROID) {
      // android triggers an annoying permission prompt if you try and move an image
      // between albums. therefore, we need to either create the album with the image
      // as the starting image, or put it directly into the album
      const album = await Album.get(ALBUM_NAME)
      if (album) {
        try {
          // if album exists, put the image straight in there
          await Asset.create(imagePath, album)
        } catch (err) {
          logger.info('Failed to create asset', {safeMessage: err})
          // however, it's possible that we don't have write permission to the album
          // try making a new one!
          try {
            await Album.create(ALBUM_NAME, [imagePath])
          } catch (err2) {
            logger.info('Failed to create asset in a fresh album', {
              safeMessage: err2,
            })
            // ... and if all else fails, just put it in DCIM
            await Asset.create(imagePath)
          }
        }
      } else {
        // otherwise, create album with asset (albums must always have at least one asset)
        await Album.create(ALBUM_NAME, [imagePath])
      }
    } else {
      await Asset.create(imagePath)
    }
  } catch (err) {
    logger.error(err instanceof Error ? err : String(err), {
      message: 'Failed to save image to media library',
    })
    throw err
  } finally {
    safeDelete(imagePath)
  }
}

export async function saveBytesToDisk(
  filename: string,
  bytes: Uint8Array,
  type: string,
) {
  // ideally we'd use `bytes.toBase64()`, but that's only baseline newly available
  let binary = ''
  for (const byte of bytes) {
    binary += String.fromCharCode(byte)
  }
  const encoded = btoa(binary)
  return await saveToDevice(filename, encoded, type)
}

export async function saveToDevice(
  filename: string,
  encoded: string,
  type: string,
) {
  try {
    if (IS_IOS) {
      await withTempFile(filename, encoded, async tmpFileUrl => {
        await Sharing.shareAsync(tmpFileUrl, {UTI: type})
      })
      return true
    } else {
      const directory = await Directory.pickDirectoryAsync()
      const file = directory.createFile(filename, type)
      await file.write(encoded, {
        encoding: EncodingType.Base64,
      })
      return true
    }
  } catch (e) {
    if (isCancelledError(e)) {
      return false
    }
    logger.error('Error occurred while saving file', {message: e})
    return false
  }
}
