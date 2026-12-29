import {type JSX} from 'react'

import {type ComposerOpts} from '#/state/shell/ShellComposerState'
export type ComposerPromptMediaOptions = Pick<
  ComposerOpts,
  'imageUris' | 'openGallery'
>
export function ComposerPromptMediaActions(props: {
  onOpenComposer: (options: ComposerPromptMediaOptions) => void
  onShortcutPress?: (shortcut: 'camera' | 'gallery') => void
}): JSX.Element
export const make: typeof ComposerPromptMediaActions
