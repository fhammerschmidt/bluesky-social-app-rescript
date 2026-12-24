import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {type ProfileLink} from '../profileLinkTypes'
export function useReportableProfileLinks(
  profile: app.bsky.actor.defs.ProfileViewDetailed,
): ProfileLink[]
export function ReportLinkDialog(props: {
  control: DialogControlProps
  links: ProfileLink[]
}): ReactElement
