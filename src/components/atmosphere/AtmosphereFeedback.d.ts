import {type Provider} from 'react'
import {type AtUriString} from '@atproto/syntax'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type UnspeccedInteractionPayload} from '#/features/feedFeedback/FeedFeedback'
import {type app} from '#/lexicons'
export type AtmosphereFeedback = (
  event: app.bsky.feed.defs.Interaction['event'],
  payload?: UnspeccedInteractionPayload,
) => void
export const AtmosphereFeedbackProvider: Provider<
  AtmosphereFeedback | undefined
>
export function useAtmosphereFeedback(): AtmosphereFeedback | undefined
export function getAtmosphereFeedbackUri(
  content: AtmosphereContent,
): AtUriString | undefined
