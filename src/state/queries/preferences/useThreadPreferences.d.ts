import {type app} from '#/lexicons'
import {type Literal} from '#/types/utils'

export type ThreadSortOption = Literal<
  app.bsky.unspecced.getPostThreadV2.$Params['sort'],
  string
>
export type ThreadViewOption = 'linear' | 'tree'
export type ThreadPreferences = {
  isLoaded: boolean
  isSaving: boolean
  sort: ThreadSortOption
  setSort: (sort: string) => void
  view: ThreadViewOption
  setView: (view: ThreadViewOption) => void
}

export function useThreadPreferences(options?: {
  save?: boolean
}): ThreadPreferences

export function normalizeSort(sort: string): ThreadSortOption
export function normalizeView(params: {
  treeViewEnabled: boolean
}): ThreadViewOption
