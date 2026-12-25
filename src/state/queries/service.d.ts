import {type UseQueryResult} from '@tanstack/react-query'

import {type com} from '#/lexicons'
export function RQKEY(serviceUrl: string): string[]
export function useServiceQuery(
  serviceUrl: string,
): UseQueryResult<com.atproto.server.describeServer.$OutputBody>
