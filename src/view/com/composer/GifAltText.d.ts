import {type EmbedPlayerParams} from '#/lib/strings/embedPlayer'
import {type Gif} from '#/features/gifPicker/types'

export declare function GifAltTextDialog(props: {
  gif: Gif
  altText: string
  onSubmit: (alt: string) => void
}): React.ReactNode

export declare function GifAltTextDialogLoaded(props: {
  vendorAltText: string
  altText: string
  onSubmit: (alt: string) => void
  params: EmbedPlayerParams
  thumb: string | undefined
}): React.ReactNode
