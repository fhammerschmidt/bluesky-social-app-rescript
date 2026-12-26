import {type EditPostState} from './useEditPostState'
export {Pencil_Stroke2_Corner2_Rounded as EditPostIcon} from '#/components/icons/SvgIconPencil'
export function useEditPostMenuItemLabel(state: EditPostState): string
export function EditPostMenuItemText(props: {
  state: EditPostState
}): React.ReactNode
export const make: typeof EditPostMenuItemText
