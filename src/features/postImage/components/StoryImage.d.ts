import {type View} from 'react-native'

import {type ThreadItemPostNumbering} from '#/screens/PostThread/components/ThreadItemPostNumber'
import {type app} from '#/lexicons'
import {type StorySky} from '../const'

export interface StoryImageProps {
  ref?: React.Ref<React.ComponentRef<typeof View>>
  post: app.bsky.feed.defs.PostView
  postNumbering?: ThreadItemPostNumbering
  sky: StorySky
  cardOnly?: boolean
  onReady?: () => void
}
export function StoryImage(props: StoryImageProps): React.ReactNode
export const make: typeof StoryImage
