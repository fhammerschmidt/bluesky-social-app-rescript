import {type PickerImage} from '#/lib/media/pickerShared'
import {type ImageMeta} from '#/state/ComposerImageState'
export function compressToFit(
  source: ImageMeta,
  options: {maxDimension: number; maxSize: number},
): Promise<PickerImage>
