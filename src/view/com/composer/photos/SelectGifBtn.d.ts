import {type Gif} from '#/features/gifPicker/types'

export declare function SelectGifBtn(props: {
  onClose?: () => void
  onSelectGif: (gif: Gif) => void
  disabled?: boolean
}): React.JSX.Element
