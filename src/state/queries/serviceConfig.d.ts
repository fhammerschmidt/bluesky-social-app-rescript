import {type UseQueryResult} from '@tanstack/react-query'
type ServiceConfig = {
  checkEmailConfirmed: boolean
  topicsEnabled: boolean
  liveNow: {did: string; domains: string[]}[]
}
export function useServiceConfigQuery(): UseQueryResult<ServiceConfig>
