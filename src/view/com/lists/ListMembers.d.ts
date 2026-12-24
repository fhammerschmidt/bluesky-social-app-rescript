import {type StyleProp, type ViewStyle} from 'react-native'

import {type ListRef} from '#/view/com/util/List'

export declare function ListMembers(props: {
  list: string
  style?: StyleProp<ViewStyle>
  scrollElRef?: ListRef
  onScrolledDownChange: (isScrolledDown: boolean) => void
  onPressTryAgain?: () => void
  renderHeader: () => React.ReactElement
  renderEmptyState: () => React.ReactElement
  testID?: string
  headerOffset?: number
  desktopFixedHeightOffset?: number
}): React.ReactElement
