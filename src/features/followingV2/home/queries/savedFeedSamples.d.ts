import {type FeedPage, type FeedPostSlice} from './postFeed'
export function RQKEY(params: {
  feeds: string[]
  generation: number | undefined
}): (string | {feeds: string[]; generation: number | undefined})[]
export function useSavedFeedSamples(props: {
  enabled: boolean
  pages: FeedPage[] | undefined
}): FeedPostSlice[][] | undefined
