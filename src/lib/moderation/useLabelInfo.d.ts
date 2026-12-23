import {type InterpretedLabelValueDefinition} from '@bsky/sdk/moderation'

import {type app, type com} from '#/lexicons'
import {type GlobalLabelStrings} from './useGlobalLabelStrings'

export interface LabelInfo {
  label: com.atproto.label.defs.Label
  def: InterpretedLabelValueDefinition
  strings: com.atproto.label.defs.LabelValueDefinitionStrings
  labeler: app.bsky.labeler.defs.LabelerViewDetailed | undefined
}

export function useLabelInfo(label: com.atproto.label.defs.Label): LabelInfo

export function getDefinition(
  labelDefs: Record<string, InterpretedLabelValueDefinition[]>,
  label: com.atproto.label.defs.Label,
): InterpretedLabelValueDefinition

export function getLabelStrings(
  locale: string,
  globalLabelStrings: GlobalLabelStrings,
  def: InterpretedLabelValueDefinition,
): com.atproto.label.defs.LabelValueDefinitionStrings
