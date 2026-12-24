import {type ReactElement, type Ref} from 'react'
import {type ViewShotRef} from 'react-native-view-shot'

import {type InviteThemeVariant} from '../themes'

export function ThemedQrCard(props: {
  variant: InviteThemeVariant
  shareUrl: string
  handle: string
  avatarUri?: string
  captureRef: Ref<ViewShotRef>
}): ReactElement | null
