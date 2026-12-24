import {type ReactElement} from 'react'

import {type useDialogControl} from '#/components/Dialog'
import {type ProfileLink} from '../profileLinkTypes'
export function LinkFormDialog(props: {
  control: ReturnType<typeof useDialogControl>
  link: ProfileLink | null
  existingUrls: string[]
  onSave: (link: ProfileLink) => void
  onRemove?: () => void
}): ReactElement
