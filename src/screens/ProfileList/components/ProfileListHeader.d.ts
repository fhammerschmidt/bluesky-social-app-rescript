import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
import {type app} from '#/lexicons'

export declare function Header(props: {
  rkey: string
  list: app.bsky.graph.defs.ListView
  preferences: UsePreferencesQueryResponse
}): React.JSX.Element
export {Header as make}
