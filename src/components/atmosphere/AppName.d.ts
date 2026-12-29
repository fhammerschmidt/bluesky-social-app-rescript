import {type AtmosphereProvider} from './AtmosphereProviders'
export function AppName(props: {
  app: AtmosphereProvider
  color?: string
  size?: 'xs' | 'sm'
  allowFontScaling?: boolean
  children: React.ReactNode
}): React.ReactElement
export function ActionRowAppName(props: {
  providerId?: string
  color?: string
}): React.ReactElement | null
