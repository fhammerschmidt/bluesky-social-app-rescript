// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type ImagePickerAsset} from 'expo-image-picker'

import {type CompressedVideo} from '#/lib/media/video/types'
export function VideoPreview(props: {
  asset: ImagePickerAsset
  video: CompressedVideo
  isActivePost: boolean
  clear: () => void
}): React.JSX.Element
