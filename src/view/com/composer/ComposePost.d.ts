import {type ComposerOpts} from '#/state/shell/ShellComposerState'
import {type CancelRef} from './ComposerLifecycle'

export function ComposePost(
  props: ComposerOpts & {cancelRef?: React.RefObject<CancelRef | null>},
): React.ReactNode
export const make: typeof ComposePost
