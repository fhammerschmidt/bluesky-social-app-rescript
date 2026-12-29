import {cleanError} from '#/lib/strings/errors'
import {type ImageMeta} from '#/state/ComposerImageState'

// Keep native catches so arbitrary JS thrown values reach the original error
// handler unwrapped. Both image setters retain their distinct nullish guards.
export function selectImage(
  kind: 'avatar' | 'banner',
  img: ImageMeta | null,
  setNew: (value: ImageMeta | null | undefined) => void,
  setUrl: (value: string | null | undefined) => void,
  setError: (value: string) => void,
) {
  setError('')
  if (img === null || (kind === 'banner' && !img)) {
    setNew(null)
    setUrl(null)
    return
  }
  try {
    setNew(img)
    setUrl(img.path)
  } catch (e) {
    setError(cleanError(e))
  }
}
