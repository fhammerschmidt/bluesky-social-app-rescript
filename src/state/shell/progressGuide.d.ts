import {type ComponentType, type PropsWithChildren} from 'react'
export enum ProgressGuideAction {
  Like = 'like',
  Follow = 'follow',
}
type ProgressGuideName = 'like-10-and-follow-7' | 'follow-10'
interface BaseProgressGuide {
  guide: ProgressGuideName
  isComplete: boolean
  [key: string]: unknown
}
export interface Like10AndFollow7ProgressGuide extends BaseProgressGuide {
  guide: 'like-10-and-follow-7'
  numLikes: number
  numFollows: number
}
export interface Follow10ProgressGuide extends BaseProgressGuide {
  guide: 'follow-10'
  numFollows: number
}
export type ProgressGuide =
  Like10AndFollow7ProgressGuide | Follow10ProgressGuide | undefined
export function useProgressGuide(guide: ProgressGuideName): ProgressGuide
export function useProgressGuideControls(): {
  startProgressGuide(guide: ProgressGuideName): void
  endProgressGuide(): void
  captureAction(action: ProgressGuideAction, count?: number): void
}
export const Provider: ComponentType<PropsWithChildren<{}>>
