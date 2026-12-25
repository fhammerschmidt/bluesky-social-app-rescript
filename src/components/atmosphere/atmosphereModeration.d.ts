import {
  type ModerationDecision,
  type ModerationOpts,
  type ModerationUI,
} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'
import {type AtmosphereContent} from './atmosphereContent'
export function moderateAtmosphereContent(
  content: AtmosphereContent,
  opts: ModerationOpts,
): ModerationDecision
export function isModerationHidden(moderation: ModerationUI): boolean
export function isActorHidden(
  actor: bsky.profile.AnyProfileView,
  opts: ModerationOpts,
): boolean
