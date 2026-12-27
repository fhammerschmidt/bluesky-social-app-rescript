import {type NewPostsPillAuthor} from '#/components/NewPostsPill'
import {type FeedPostSlice, type StagedPage} from './queries/postFeed'
type Row = {type: string; key: string; slice?: FeedPostSlice}
type Page = {fetchedAt: number; slices: readonly FeedPostSlice[]}
export type PrependOffer = {
  keys: string[]
  count: number
  authors: NewPostsPillAuthor[]
}
export function getPrependOffer(
  rows: readonly Row[],
  page: Page,
): PrependOffer | undefined
export function livePrependOffer(
  offer: PrependOffer,
  rows: readonly Row[],
): {topKey: string | undefined; authors: NewPostsPillAuthor[]}
export function usePrependPill(props: {
  enabled: boolean
  isActive: boolean
  staged: StagedPage | undefined
  rows: readonly Row[]
  pages: readonly Page[] | undefined
  offsetY: {get(): number}
  scrollToTop: () => void
  onRead: () => void
}): {
  visible: boolean
  count: number
  authors: NewPostsPillAuthor[]
  onPress: () => void
}
