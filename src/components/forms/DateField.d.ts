import type {ComponentType} from 'react'

import type {DateFieldProps} from './DateField/types'
import {LabelText} from './TextField'

export const DateField: ComponentType<DateFieldProps>
export const make: typeof DateField
export {LabelText}
export const utils: {
  toSimpleDateString: (date: Date | string) => string
  toLocalMidnight: (date: Date | string) => Date
  toAppleLocale: (locale: string) => string
}
