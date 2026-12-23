import {type PickerImage} from '#/lib/media/picker.shared'
import {type ComposerImage} from '#/state/gallery'
export function compressImage(
  img: ComposerImage,
  opts: {maxDimension: number; maxSize: number},
): Promise<PickerImage>
