import {
  type ForwardRefExoticComponent,
  type PropsWithoutRef,
  type RefAttributes,
} from 'react'

import {type ListMethods, type ListProps} from './List'

export const List: ForwardRefExoticComponent<
  PropsWithoutRef<ListProps> & RefAttributes<ListMethods>
>
