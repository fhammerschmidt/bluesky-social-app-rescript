import {type ComponentType, type Ref} from 'react'

import {type BottomSheetViewProps} from './BottomSheetTypes'

export interface BottomSheetNativeComponent {
  present(): void
  dismiss(): void
}

export const BottomSheetNativeComponent: ComponentType<
  BottomSheetViewProps & {ref?: Ref<BottomSheetNativeComponent>}
> & {
  dismissAll(): Promise<void>
}
