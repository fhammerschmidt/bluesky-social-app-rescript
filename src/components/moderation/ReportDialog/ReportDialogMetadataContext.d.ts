import {type ComponentType, type PropsWithChildren, type RefObject} from 'react'
export type ReportDialogMetadata = {videoTimestampSeconds?: number}
export type ReportDialogMetadataRef = RefObject<ReportDialogMetadata>
export const Provider: ComponentType<PropsWithChildren>
export function useReportDialogMetadataContext(): ReportDialogMetadataRef | null
