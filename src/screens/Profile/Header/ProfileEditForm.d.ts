import {type MessageDescriptor} from '@lingui/core'

import {type ImageMeta} from '#/state/gallery'
import {type Theme} from '#/alf'
import {type DialogControlProps} from '#/components/Dialog'
import {type ProfileLink} from '#/features/profileLinks'
type Translate = (descriptor: MessageDescriptor) => string
export function cancelButton(
  l: Translate,
  onPressCancel: () => void,
): React.ReactElement
export function saveButton(
  l: Translate,
  t: Theme,
  dirty: boolean,
  onPressSave: () => Promise<void>,
  isSaving: boolean,
  displayNameTooLong: boolean,
  descriptionTooLong: boolean,
): React.ReactElement
export function render(props: {
  l: Translate
  t: Theme
  isDraggingLinks: boolean
  cancelButton: () => React.ReactElement
  saveButton: () => React.ReactElement
  userBanner: string | null | undefined
  onSelectNewBanner: (img: ImageMeta | null) => void
  userAvatar: string | null | undefined
  onSelectNewAvatar: (img: ImageMeta | null) => void
  isUpdateProfileError: boolean
  updateProfileError: unknown
  imageError: string
  displayNameTooLong: boolean
  displayName: string
  setDisplayName: (v: string) => void
  showVerificationWarning: boolean
  descriptionTooLong: boolean
  description: string
  setDescription: (v: string) => void
  pronouns: string
  pronounsControl: DialogControlProps
  setPronouns: (v: string) => void
  linksEnabled: boolean
  links: ProfileLink[] | undefined
  did: string
  setEditedLinks: (v: ProfileLink[]) => void
  onDragStateChange: (dragging: boolean) => void
}): React.ReactElement
