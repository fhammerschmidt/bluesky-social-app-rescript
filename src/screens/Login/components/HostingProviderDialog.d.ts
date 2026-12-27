import type {ComponentType} from 'react'

import type {DialogOuterProps} from '#/components/Dialog'
export const HostingProviderDialog: ComponentType<{
  control: DialogOuterProps['control']
  currentOverride: string | null
  isEmail: boolean
  onSelectManual: (url: string) => void
  onSelectAutomatic: () => void
}>
export const make: typeof HostingProviderDialog
