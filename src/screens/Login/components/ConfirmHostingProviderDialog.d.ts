import type {ComponentType} from 'react'

import type {DialogOuterProps} from '#/components/Dialog'
export const ConfirmHostingProviderDialog: ComponentType<{
  control: DialogOuterProps['control']
  host: string
  identifier: string
  passwordLength: number
  onConfirm: () => void
}>
export const make: typeof ConfirmHostingProviderDialog
