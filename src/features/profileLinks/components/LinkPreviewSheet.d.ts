import {type ReactElement} from 'react'
import {type GestureResponderEvent} from 'react-native'

import {type DialogControlProps} from '#/components/Dialog'
import {type ProfileLink} from '../profileLinkTypes'
export function LinkPreviewSheet(props: {
  control: DialogControlProps
  link: ProfileLink | null
  onOpen: (link: ProfileLink, e: GestureResponderEvent) => void
  onReport?: () => void
}): ReactElement
