import {type ComponentType} from 'react'

import {type ViewStyleProp} from '#/alf'
export const SubtleHover: ComponentType<
  ViewStyleProp & {hover: boolean; web?: boolean; native?: boolean}
>
export const make: typeof SubtleHover
