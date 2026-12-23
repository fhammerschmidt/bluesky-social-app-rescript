import {
  type InterpretedLabelValueDefinition,
  type ModerationCause,
  type ModerationOpts,
  type ModerationUI,
} from '@bsky/sdk/moderation'

import {type AppModerationCause} from '#/components/Pills'
import {type app, type com} from '#/lexicons'

export const ADULT_CONTENT_LABELS: readonly ['sexual', 'nudity', 'porn']
export const OTHER_SELF_LABELS: readonly ['graphic-media']
export const SELF_LABELS: readonly ['sexual', 'nudity', 'porn', 'graphic-media']
export type AdultSelfLabel = (typeof ADULT_CONTENT_LABELS)[number]
export type OtherSelfLabel = (typeof OTHER_SELF_LABELS)[number]
export type SelfLabel = (typeof SELF_LABELS)[number]
export function getModerationCauseKey(
  cause: ModerationCause | AppModerationCause,
): string
export function isJustAMute(modui: ModerationUI): boolean
export function moduiContainsHideableOffense(modui: ModerationUI): boolean
export function labelIsHideableOffense(
  label: com.atproto.label.defs.Label,
): boolean
export function filterUserFacingLabels(
  labels: com.atproto.label.defs.Label[],
  currentAccountDid: string | undefined,
): com.atproto.label.defs.Label[]
export function getLabelingServiceTitle(profile: {
  displayName?: string
  handle: string
}): string
export function lookupLabelValueDefinition(
  labelValue: string,
  customDefs: InterpretedLabelValueDefinition[] | undefined,
): InterpretedLabelValueDefinition | undefined
export function isAppLabeler(
  labeler:
    | string
    | app.bsky.labeler.defs.LabelerView
    | app.bsky.labeler.defs.LabelerViewDetailed,
): boolean
export function isLabelerSubscribed(
  labeler:
    | string
    | app.bsky.labeler.defs.LabelerView
    | app.bsky.labeler.defs.LabelerViewDetailed,
  modOpts: ModerationOpts,
): true | ModerationOpts['prefs']['labelers'][number] | undefined
export type Subject = {uri: string; cid: string} | {did: string}
export function useLabelSubject(props: {label: com.atproto.label.defs.Label}): {
  subject: Subject
}
export function unique(
  value: ModerationCause,
  index: number,
  array: ModerationCause[],
): boolean
