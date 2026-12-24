import {type ForwardRefExoticComponent, type RefAttributes} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type ListRef} from '#/view/com/util/List'
import {type SectionRef} from '#/screens/Profile/Sections/types'
type Props = {
  listUri: string
  moderationOpts: ModerationOpts
  headerHeight: number
  scrollElRef: ListRef
}
export const ProfilesList: ForwardRefExoticComponent<
  Props & RefAttributes<SectionRef>
>
export const make: typeof ProfilesList
