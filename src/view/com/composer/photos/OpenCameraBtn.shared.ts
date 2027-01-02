import {type ComposerImage} from '#/state/ComposerImageState'

export type OpenCameraBtnProps = {
  disabled?: boolean
  onAdd: (next: ComposerImage[]) => void
}
