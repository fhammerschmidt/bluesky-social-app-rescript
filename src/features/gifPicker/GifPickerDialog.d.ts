import {type DialogControlProps} from '#/components/Dialog'
import {type Gif} from '#/features/gifPicker/types'

export declare function GifPickerDialog(props: {
  control: DialogControlProps
  onClose?: () => void
  onSelectGif: (gif: Gif) => void
}): React.JSX.Element
