import {type JSX} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type MyListsFilter} from '#/state/queries/my-lists'
import {type app} from '#/lexicons'

export declare function MyLists(props: {
  filter: MyListsFilter
  inline?: boolean
  style?: StyleProp<ViewStyle>
  renderItem?: (
    list: app.bsky.graph.defs.ListView,
    index: number,
  ) => JSX.Element
  testID?: string
}): JSX.Element
