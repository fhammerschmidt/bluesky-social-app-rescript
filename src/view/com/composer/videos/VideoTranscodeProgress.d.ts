// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type ImagePickerAsset} from 'expo-image-picker'
export function VideoTranscodeProgress(props: {
  asset: ImagePickerAsset
  progress: number
  clear: () => void
}): React.JSX.Element
