import {type ListMethods} from '#/view/com/util/List'
import {type Gif} from '#/features/gifPicker/types'

type Props = {
  items: Gif[]
  header: React.ReactNode
  hasData: boolean
  isFetchingNextPage: boolean
  error: unknown
  fetchNextPage: () => Promise<unknown>
  onEndReached: () => void
  onSelectGif: (gif: Gif) => void
}

export declare const GifPickerGrid: React.ForwardRefExoticComponent<
  Props & React.RefAttributes<ListMethods>
>
