import {type ComponentType} from 'react'

import {type ComposerImage} from '#/state/ComposerImageState'
export type OpenCameraBtnProps = {
  disabled?: boolean
  onAdd: (next: ComposerImage[]) => void
}
export const OpenCameraBtn: ComponentType<OpenCameraBtnProps>
export const make: typeof OpenCameraBtn
