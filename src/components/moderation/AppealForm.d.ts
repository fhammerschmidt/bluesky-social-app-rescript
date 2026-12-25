import {type ComponentType} from 'react'

import {type DialogOuterProps} from '#/components/Dialog'
import {type com} from '#/lexicons'
export const AppealForm: ComponentType<{
  label: com.atproto.label.defs.Label
  control: DialogOuterProps['control']
  onPressBack: () => void
}>
export const make: typeof AppealForm
