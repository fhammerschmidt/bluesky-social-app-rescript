// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type StyleProp, type ViewStyle} from 'react-native'
import {type AnimatedStyle} from 'react-native-reanimated'

import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate'
import {type app} from '#/lexicons'
export function ThreadgateBtn(props: {
  postgate: app.bsky.feed.postgate.Main
  onChangePostgate: (v: app.bsky.feed.postgate.Main) => void
  threadgateAllowUISettings: ThreadgateAllowUISetting[]
  onChangeThreadgateAllowUISettings: (v: ThreadgateAllowUISetting[]) => void
  hasPoll?: boolean
  style?: StyleProp<AnimatedStyle<ViewStyle>>
}): React.JSX.Element
