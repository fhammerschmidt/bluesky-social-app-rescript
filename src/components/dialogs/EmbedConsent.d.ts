import {type ComponentType} from 'react'

import {type EmbedPlayerSource} from '#/lib/strings/embedPlayer'
import {type DialogControlProps} from '#/components/Dialog'
export const EmbedConsentDialog: ComponentType<{
  control: DialogControlProps
  source: EmbedPlayerSource
  onAccept: () => void
}>
export const make: typeof EmbedConsentDialog
