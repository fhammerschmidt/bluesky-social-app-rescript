import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'
import {type ProfileLink} from './profileLinkTypes'

export function filterModeratedLinkViews(
  views: app.bsky.actor.defs.ProfileLinkView[] | undefined,
  moderationOpts: ModerationOpts,
): app.bsky.actor.defs.ProfileLinkView[] | undefined
export function linksFromProfileView(
  views: app.bsky.actor.defs.ProfileLinkView[] | undefined,
): ProfileLink[]
export function linksFromRecords(
  refs: {uri: string; cid: string}[] | undefined,
  records: {uri: string; cid: string; value: app.bsky.actor.link.Main}[],
): ProfileLink[]
export function truncateTitle(title: string): string
export function sameProfileLinks(a: ProfileLink[], b: ProfileLink[]): boolean
