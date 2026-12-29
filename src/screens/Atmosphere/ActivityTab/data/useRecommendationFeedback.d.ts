import {type AtmosphereFeedback} from '#/components/atmosphere/AtmosphereFeedback'
import {type RecommendedItem} from './mix'
export function useRecommendationFeedback(
  data:
    | {
        items: RecommendedItem[]
        recIdStr: string
        feedUri: string
        feedDid: string
      }
    | undefined,
): {
  forItem: (item: RecommendedItem) => AtmosphereFeedback | undefined
  onItemSeen: (item: RecommendedItem, position: number | undefined) => void
}
