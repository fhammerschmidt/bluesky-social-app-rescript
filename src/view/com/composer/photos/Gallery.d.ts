// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type ComposerImage} from '#/state/ComposerImageState'
import {type PostAction} from '../state/composer'
export function Gallery(props: {
  images: ComposerImage[]
  dispatch: (action: PostAction) => void
}): React.ReactNode
