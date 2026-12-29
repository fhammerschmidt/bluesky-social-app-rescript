import {type ComposerImage} from '#/state/ComposerImageState'
import {type DialogOuterProps} from '#/components/Dialog'

type Props = {
  control: DialogOuterProps['control']
  image: ComposerImage
  onChange: (next: ComposerImage) => void
  sourceViewTag?: number
}

export declare function ImageAltTextDialog(props: Props): React.ReactNode
