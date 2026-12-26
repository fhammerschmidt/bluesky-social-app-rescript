import {type ThreadPreferences} from '#/state/queries/preferences/useThreadPreferences'
export function HeaderDropdown(
  props: Pick<ThreadPreferences, 'sort' | 'setSort' | 'view' | 'setView'>,
): React.ReactNode
export const make: typeof HeaderDropdown
