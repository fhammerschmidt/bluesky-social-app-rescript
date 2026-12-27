import type {ComponentType} from 'react'

import type {DialogOuterProps} from '#/components/Dialog'
export const ServerInputDialog: ComponentType<{
  control: DialogOuterProps['control']
  onSelect: (url: string) => void
}>
export const make: typeof ServerInputDialog
