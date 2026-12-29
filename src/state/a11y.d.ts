import {type PropsWithChildren} from 'react'

export function useA11y(): {
  reduceMotionEnabled: boolean
  screenReaderEnabled: boolean
}
export function Provider(props: PropsWithChildren): React.JSX.Element
export const make: typeof Provider
