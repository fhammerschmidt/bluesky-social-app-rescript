import {type ComponentType, type PropsWithChildren} from 'react'
export const ActionSummaryText: ComponentType<
  PropsWithChildren<{header: string; date?: Date}>
>
export const make: typeof ActionSummaryText
