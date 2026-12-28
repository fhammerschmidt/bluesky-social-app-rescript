import {type EventArg} from '@react-navigation/native'
export function useWebScrollRestoration():
  | {focus: (event: EventArg<'focus', boolean | undefined, unknown>) => void}
  | undefined
