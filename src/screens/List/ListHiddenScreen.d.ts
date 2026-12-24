import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
import {type app} from '#/lexicons'

export declare function ListHiddenScreen(props: {
  list: app.bsky.graph.defs.ListView
  preferences: UsePreferencesQueryResponse
}): React.JSX.Element
export {ListHiddenScreen as make}
