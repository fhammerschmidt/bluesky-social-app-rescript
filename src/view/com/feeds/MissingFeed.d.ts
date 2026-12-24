import {type StyleProp, type ViewStyle} from 'react-native'

interface MissingFeedProps {
  style?: StyleProp<ViewStyle>
  hideTopBorder?: boolean
  uri: string
  error?: unknown
}

export declare function MissingFeed(props: MissingFeedProps): React.ReactElement
