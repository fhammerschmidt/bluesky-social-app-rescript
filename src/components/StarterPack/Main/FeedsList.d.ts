import {type ForwardRefExoticComponent, type RefAttributes} from 'react'

import {type ListRef} from '#/view/com/util/List'
import {type SectionRef} from '#/screens/Profile/Sections/types'
import {type app} from '#/lexicons'
type Props = {
  feeds: app.bsky.feed.defs.GeneratorView[]
  headerHeight: number
  scrollElRef: ListRef
}
export const FeedsList: ForwardRefExoticComponent<
  Props & RefAttributes<SectionRef>
>
export const make: typeof FeedsList
