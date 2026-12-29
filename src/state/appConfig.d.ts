import {type PropsWithChildren} from 'react'

type AppConfigResponse = {
  liveNow: {allow: string[]; exceptions: {did: string; allow: string[]}[]}
}
export const DEFAULT_APP_CONFIG_RESPONSE: AppConfigResponse
export function prefetchAppConfig(): Promise<void>
export function useAppConfig(): AppConfigResponse
export function Provider(props: PropsWithChildren): React.JSX.Element
export const make: typeof Provider
