import {type CancelRef} from '#/view/com/composer/ComposerLifecycle'
import {type app} from '#/lexicons'
export function EditPostComposer(props: {
  post: app.bsky.feed.defs.PostView
  cancelRef?: React.RefObject<CancelRef | null>
}): React.ReactNode
export const make: typeof EditPostComposer
