import {type StyleProp, type ViewStyle} from 'react-native'

import {type app} from '#/lexicons'
import {type PublicApiProps} from './types'
export type DocumentRecommenders = {
  actors: app.bsky.actor.defs.ProfileViewBasic[]
  actorCount: number
}
export function Document(
  props: PublicApiProps & {
    view: app.bsky.embed.external.ViewArticle
    variant?: 'default' | 'compact'
    recommenders?: DocumentRecommenders
    enableAuthorBylineFallback?: boolean
    style?: StyleProp<ViewStyle>
  },
): React.ReactNode
