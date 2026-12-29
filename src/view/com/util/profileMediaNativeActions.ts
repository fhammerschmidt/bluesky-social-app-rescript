import {IMAGE_SIZE_CONFIG_2K_1MB} from '#/lib/constants'
import {compressIfNeeded} from '#/lib/media/manip'
import {openCropper, openPicker} from '#/lib/media/picker'
import {type PickerImage} from '#/lib/media/pickerShared'
import {isCancelledError} from '#/lib/strings/errors'
import {logger} from '#/logger'
import {
  type ComposerImage,
  createComposerImage,
} from '#/state/ComposerImageState'
import {type DialogControlProps} from '#/components/Dialog'
import {type useSheetWrapper} from '#/components/Dialog/DialogSheetWrapper'
import {IS_NATIVE} from '#/env'

// Keep the native catch and permission/picker outside it, exactly as in the
// original banner callback. Optional callback arguments must not
// be evaluated on native when the callback is missing.
export async function openBannerLibrary({
  onSelect,
  requestPhotoAccessIfNeeded,
  sheetWrapper,
  setRawImage,
  editImageDialogControl,
}: {
  onSelect?: ((img: PickerImage | null) => void) | null
  requestPhotoAccessIfNeeded: () => Promise<boolean>
  sheetWrapper: ReturnType<typeof useSheetWrapper>
  setRawImage: (img: ComposerImage) => void
  editImageDialogControl: DialogControlProps
}) {
  if (!(await requestPhotoAccessIfNeeded())) return
  const items = await sheetWrapper(openPicker())
  if (!items[0]) return
  try {
    if (IS_NATIVE) {
      if (onSelect) {
        onSelect(
          await compressIfNeeded(
            await openCropper({imageUri: items[0].path, aspectRatio: 3 / 1}),
            IMAGE_SIZE_CONFIG_2K_1MB,
          ),
        )
      }
    } else {
      setRawImage(await createComposerImage(items[0]))
      editImageDialogControl.open()
    }
  } catch (e) {
    if (!isCancelledError(e)) {
      logger.error('Failed to crop banner', {error: e})
    }
  }
}

// Avatar selection is required and uses the original square/circle crop shape.
// Keep permission/picker outside the catch just as the banner does.
export async function openAvatarLibrary({
  onSelect,
  requestPhotoAccessIfNeeded,
  sheetWrapper,
  setRawImage,
  editImageDialogControl,
  circular,
}: {
  onSelect: (img: PickerImage | null) => void
  requestPhotoAccessIfNeeded: () => Promise<boolean>
  sheetWrapper: ReturnType<typeof useSheetWrapper>
  setRawImage: (img: ComposerImage) => void
  editImageDialogControl: DialogControlProps
  circular: boolean
}) {
  if (!(await requestPhotoAccessIfNeeded())) return
  const items = await sheetWrapper(openPicker({aspect: [1, 1]}))
  const item = items[0]
  if (!item) return
  try {
    if (IS_NATIVE) {
      onSelect(
        await compressIfNeeded(
          await openCropper({
            imageUri: item.path,
            shape: circular ? 'circle' : 'rectangle',
            aspectRatio: 1,
          }),
          IMAGE_SIZE_CONFIG_2K_1MB,
        ),
      )
    } else {
      setRawImage(await createComposerImage(item))
      editImageDialogControl.open()
    }
  } catch (e) {
    if (!isCancelledError(e)) {
      logger.error('Failed to crop avatar', {error: e})
    }
  }
}
