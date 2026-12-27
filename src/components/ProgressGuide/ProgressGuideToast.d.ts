import {type ForwardRefExoticComponent, type RefAttributes} from 'react'
export interface ProgressGuideToastRef {
  open(): void
  close(): void
}
export interface ProgressGuideToastProps {
  title: string
  subtitle?: string
  visibleDuration?: number
}
export const ProgressGuideToast: ForwardRefExoticComponent<
  ProgressGuideToastProps & RefAttributes<ProgressGuideToastRef>
>
