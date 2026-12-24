import {type UseQueryResult} from '@tanstack/react-query'

import {type parseStarterPackUri} from '#/lib/strings/starterPack'

export function RQKEY(code: string): string[]
export function useResolvedStarterPackShortLink(props: {
  code: string
}): UseQueryResult<ReturnType<typeof parseStarterPackUri>>
