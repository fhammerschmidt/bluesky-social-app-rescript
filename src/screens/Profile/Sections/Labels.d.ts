import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type ListRef} from '#/view/com/util/List'
import {type app} from '#/lexicons'
import {type SectionRef} from './types'
interface LabelsSectionProps {
  ref: React.Ref<SectionRef>
  isLabelerLoading: boolean
  labelerInfo: app.bsky.labeler.defs.LabelerViewDetailed | undefined
  labelerError: Error | null
  moderationOpts: ModerationOpts
  scrollElRef: ListRef
  headerHeight: number
  isFocused: boolean
  setScrollViewTag: (tag: number | null) => void
}

export function ProfileLabelsSection(
  props: LabelsSectionProps,
): React.ReactElement
export function LabelerListHeader(props: {
  isLabelerLoading: boolean
  labelerError?: Error | null
  labelerInfo?: app.bsky.labeler.defs.LabelerViewDetailed
  hasValues: boolean
  isSubscribed: boolean
}): React.ReactElement
