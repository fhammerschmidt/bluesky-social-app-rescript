import {type ComponentType} from 'react'

import {type Follow10ProgressGuide} from '#/state/shell/progressGuide'
import {type DialogOuterProps} from '#/components/Dialog'
export const FollowDialog: ComponentType<{
  guide: Follow10ProgressGuide
  showArrow?: boolean
}>
export const FollowDialogWithoutGuide: ComponentType<{
  control: DialogOuterProps['control']
}>
