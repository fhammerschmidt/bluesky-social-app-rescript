import {type ReactElement} from 'react'

import {type ProfileLink} from '../profileLinkTypes'
export function ProfileLinksEditor(props: {
  did: string
  links: ProfileLink[]
  onChange: (links: ProfileLink[]) => void
  onDragStateChange?: (dragging: boolean) => void
}): ReactElement
