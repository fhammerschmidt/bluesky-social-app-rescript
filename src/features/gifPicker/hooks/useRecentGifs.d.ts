import {type Gif} from '#/features/gifPicker/types'

export declare function useRecentGifs(): {
  getRecents: () => Gif[]
  addRecent: (gif: Gif) => void
  hasRecents: boolean
}
