import {type ComponentType} from 'react'
import {type ModerationCause} from '@bsky/sdk/moderation'

import * as Dialog from '#/components/Dialog'
import {type AppModerationCause} from '#/components/Pills'
export interface ModerationDetailsDialogProps {
  control: Dialog.DialogOuterProps['control']
  modcause?: ModerationCause | AppModerationCause
}
export const ModerationDetailsDialog: ComponentType<ModerationDetailsDialogProps>
export const make: typeof ModerationDetailsDialog
export const useModerationDetailsDialogControl: typeof Dialog.useDialogControl
