import {type ReactNode} from 'react'
import {type ImagePickerAsset} from 'expo-image-picker'

export type AssetType = 'video' | 'image' | 'gif'
export type SelectMediaButtonProps = {
  disabled?: boolean
  /** If set, this limits the types of assets that can be selected. */
  allowedAssetTypes: AssetType | undefined
  selectedAssetsCount: number
  onSelectAssets: (props: {
    type: AssetType
    assets: ImagePickerAsset[]
    errors: string[]
  }) => void | Promise<void>
  /** If true, automatically open the media picker when the component mounts. */
  autoOpen?: boolean
}
export function SelectMediaButton(props: SelectMediaButtonProps): ReactNode
