import {type ComponentType, type Dispatch, type ReactNode} from 'react'

import {type app} from '#/lexicons'
import {
  type NciiQualification as NciiQualificationState,
  type ReportAction,
} from './ReportState'
import {
  type ReportCategoryConfig,
  type ReportOption,
} from './utils/useReportOptions'
export declare const IncludeVideoTimestampToggle: ComponentType<{
  seconds: number
  selected: boolean
  onChange: (selected: boolean) => void
}>
export declare const ActionOnce: ComponentType<{
  check: () => boolean
  callback: () => void
}>
export declare const StepOuter: ComponentType<{children: ReactNode}>
export declare const StepTitle: ComponentType<{
  index: number
  title: string
  activeIndex1: number
}>
export declare const CategoryCard: ComponentType<{
  option: ReportCategoryConfig
  onSelect?: (option: ReportCategoryConfig) => void
}>
export declare const OptionCard: ComponentType<{
  option: ReportOption
  onSelect?: (option: ReportOption) => void
}>
export declare const NciiQualification: ComponentType<{
  ncii: NciiQualificationState
  dispatch: Dispatch<ReportAction>
}>
export declare const OptionCardSkeleton: ComponentType<Record<string, never>>
export declare const LabelerCard: ComponentType<{
  labeler: app.bsky.labeler.defs.LabelerViewDetailed
  onSelect?: (option: app.bsky.labeler.defs.LabelerViewDetailed) => void
}>
