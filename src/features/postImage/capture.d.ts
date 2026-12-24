import {type View} from 'react-native'
export function captureView(
  view: React.RefObject<React.ComponentRef<typeof View> | null>,
  size: {width: number; height: number},
): Promise<string>
export function releaseCapturedView(uri: string): void
