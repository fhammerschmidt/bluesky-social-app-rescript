import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
export type AtmosphereApp = app.bsky.unspecced.getAtmosphereApps.AppCard & {
  id: string
  title: string
}
export const useAtmosphereAppsQueryRoot: 'useAtmosphereAppsQuery'
export function useAtmosphereAppsQuery(): UseQueryResult<AtmosphereApp[]>
export function useAtmosphereFeaturedAppsQuery(): UseQueryResult<
  AtmosphereApp[]
>
