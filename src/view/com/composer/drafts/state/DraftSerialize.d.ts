import {type LinkResolvers} from '#/lib/api/resolve'
import {type ComposerState} from '#/view/com/composer/state/composer'
import {type app} from '#/lexicons'

export function composerStateToDraft(
  clients: LinkResolvers,
  state: ComposerState,
): Promise<{
  draft: app.bsky.draft.defs.Draft
  localRefPaths: Map<string, string>
}>
