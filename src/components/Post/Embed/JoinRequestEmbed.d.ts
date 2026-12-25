import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type ChatInvitePreview} from '#/state/queries/join-links'
type BodyProps = {style?: StyleProp<ViewStyle>; onOpen?: () => void}
export const JoinRequestEmbedBody: ComponentType<BodyProps>
export const JoinRequestEmbed: ComponentType<
  BodyProps & {code?: string; preview?: ChatInvitePreview}
>
