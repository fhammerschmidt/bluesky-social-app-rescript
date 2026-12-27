import {type interpretLabelValueDefinitions} from '@bsky/sdk/moderation'
import {type UseQueryResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'

type Labeler = app.bsky.labeler.defs.LabelerViewDetailed
export function useMyLabelersQuery(options?: {
  excludeNonConfigurableLabelers?: boolean
}): {
  isLoading: boolean
  error: Error | null
  data: Labeler[] | undefined
  refetch: UseQueryResult<Labeler[]>['refetch']
}
export function useLabelDefinitionsQuery(): {
  labelDefs: Record<string, ReturnType<typeof interpretLabelValueDefinitions>>
  labelers: Labeler[]
}
