import {type KeyboardEvent, type KeyboardEventName} from 'react-native'
export function useOnKeyboard(
  eventName: KeyboardEventName,
  cb: (event: KeyboardEvent) => unknown,
): void
