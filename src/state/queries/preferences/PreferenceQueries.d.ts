import {type UseQueryResult} from '@tanstack/react-query'

import {type StructuredQueryKey} from '../util'
import {type UsePreferencesQueryResponse} from './types'

export const preferencesQueryKey: StructuredQueryKey<{}>
export function usePreferencesQuery(): UseQueryResult<UsePreferencesQueryResponse>
