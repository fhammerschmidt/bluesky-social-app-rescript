import {type ScrollHandlers} from 'react-native-reanimated'
export function useAnchorCorrectionScrollHandlers(
  enabled: boolean,
): ScrollHandlers<Record<string, unknown>>
