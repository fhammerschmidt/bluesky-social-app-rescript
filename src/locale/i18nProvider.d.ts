import {type ReactNode} from 'react'
import {type Locale} from 'date-fns'

export function make(props: {children: ReactNode}): React.JSX.Element
export function useDateLocale(): Locale
