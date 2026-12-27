import {type ComponentType} from 'react'
export const ProgressGuideTask: ComponentType<{
  current: number
  total: number
  title: string
  subtitle?: string
  tabularNumsTitle?: boolean
}>
