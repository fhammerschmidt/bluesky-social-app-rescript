import {type ComponentType} from 'react'
export const HostingProvider: ComponentType<{
  serviceUrl: string
  onSelectServiceUrl: (provider: string) => void
  onOpenDialog?: () => void
  minimal?: boolean
}>
export const make: typeof HostingProvider
