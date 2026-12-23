import {
  type ModerationDecision,
  type ModerationOpts,
  type ModerationSubjectExternalView,
} from '@bsky/sdk/moderation'
export function moderateExternalView(
  view: ModerationSubjectExternalView,
  opts: ModerationOpts,
): ModerationDecision
