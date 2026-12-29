import {type ComposerImage} from '#/state/ComposerImageState'
import {type PostAction} from './state/composer'

export function useAddImagesWithCap(
  currentCount: number,
  dispatchPostAction: (action: PostAction) => void,
): (next: ComposerImage[]) => void
