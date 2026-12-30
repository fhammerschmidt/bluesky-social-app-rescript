import {type ComposerOpts} from '#/state/shell/ShellComposerState'

export function useOpenComposer(): {
  openComposer: (opts: ComposerOpts) => void
}
