import {type ForwardRefExoticComponent, type RefAttributes} from 'react'

import {type ListRef} from '#/view/com/util/List'
import {type SectionRef} from '#/screens/Profile/Sections/types'
type Props = {listUri: string; headerHeight: number; scrollElRef: ListRef}
export const PostsList: ForwardRefExoticComponent<
  Props & RefAttributes<SectionRef>
>
export const make: typeof PostsList
