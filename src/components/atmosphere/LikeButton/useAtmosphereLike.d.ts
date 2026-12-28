import {type AtUriString} from '@atproto/syntax'

import {type AtmosphereFirstActionSubject} from '#/components/atmosphere/dialogs/AtmosphereFirstActionWelcomeDialog'
import {type app, type com} from '#/lexicons'

type AtmosphereLikeKind = 'recommend' | 'favorite' | 'subscribe'
type LikeableView = {
  title?: string
  likeCount?: number
  viewer?: {like?: AtUriString}
  associatedRefs?: com.atproto.repo.strongRef.Main[]
}
export function toSubscribableView(
  view: app.bsky.embed.external.ViewArticlePublication,
): LikeableView
export function useAtmosphereLikeCount(
  view: LikeableView,
  kind: AtmosphereLikeKind,
): number
export function useAtmosphereLike(
  view: LikeableView,
  kind: AtmosphereLikeKind,
  source: 'card' | 'cardMenu',
  welcome: {
    subject: AtmosphereFirstActionSubject | undefined
  },
): {canLike: boolean; isLiked: boolean; likeCount: number; toggle: () => void}
