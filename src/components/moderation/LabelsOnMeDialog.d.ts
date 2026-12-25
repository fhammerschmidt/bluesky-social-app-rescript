import {type ComponentType} from 'react'

import type * as Dialog from '#/components/Dialog'
import {type com} from '#/lexicons'
export interface LabelsOnMeDialogProps {
  control: Dialog.DialogOuterProps['control']
  labels: com.atproto.label.defs.Label[]
  type: 'account' | 'content'
}
export const LabelsOnMeDialog: ComponentType<LabelsOnMeDialogProps>
export const make: typeof LabelsOnMeDialog
export const useLabelsOnMeDialogControl: typeof Dialog.useDialogControl
