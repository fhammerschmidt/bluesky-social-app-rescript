import {type PickerImage} from '#/lib/media/pickerShared'
import {type ComposerImage} from '#/state/ComposerImageState'
export function compressImage(
  img: ComposerImage,
  opts: {maxDimension: number; maxSize: number},
): Promise<PickerImage>
