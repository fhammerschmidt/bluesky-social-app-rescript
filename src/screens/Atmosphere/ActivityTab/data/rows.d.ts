import {type AtUriString} from '@atproto/syntax'
import {type ModerationOpts, type ModerationUI} from '@bsky/sdk/moderation'

import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type app, type site} from '#/lexicons'
import type * as bsky from '#/types/bsky'
type Profile = bsky.profile.AnyProfileView
export type TimelinePage = Pick<
  app.bsky.unspecced.getAtmosphereTimelineV2.$OutputBody,
  'feed' | 'relatedViews'
>
export type TimelineEntry = TimelinePage['feed'][number]
type Subject = app.bsky.unspecced.getAtmosphereTimelineV2.ActivitySubject
type SubjectView = Subject['view']

/** Activity collections (record NSIDs) this tab knows how to render. */
type ActivityCollection =
  | 'site.standard.document'
  | 'site.standard.graph.recommend'
  | 'site.standard.graph.subscription'
  | 'social.grain.gallery'
  | 'place.stream.livestream'

/**
 * Activity on the card's content by people the viewer follows, named in its
 * social proof, e.g. "Recommended by Danielle +2 others".
 */
export type RelatedActivity = {
  collection: typeof site.standard.graph.recommend.$type
  /** Actors to show, with moderated ones left out. Never empty. */
  actors: app.bsky.actor.defs.ProfileViewBasic[]
  /** Every actor, including moderated ones, for "+N". */
  actorCount: number
}

export type ActivityCardRow = {
  kind: 'card'
  key: string
  collection: ActivityCollection
  /** The lead actor, shown as the avatar and first name in the sentence. */
  actor: Profile
  /**
   * Actors to show in the header, newest first and starting with `actor`. A
   * subject group lists every actor the viewer can see that the timeline
   * returned a profile for (at most three); other rows list just `actor`.
   */
  actors: Profile[]
  /** Distinct actors besides `actor`, including hidden ones ("and 2 others"). */
  otherActorCount: number
  /** Activities in this row; more than one means an actor group. */
  activityCount: number
  /**
   * The timeline entry the row came from: one activity, one actor's
   * activities (`actorGroup`), or several actors' on one record
   * (`subjectGroup`).
   */
  grouping: 'single' | 'actorGroup' | 'subjectGroup'
  /**
   * What each activity in an actor group targets (the articles, not the
   * recommends), newest first, for the linked content count.
   */
  subjectUris?: AtUriString[]
  /**
   * Every visible item in an actor group of more than one subject, starting
   * with `content`. Ordered by `sortGroupItems`, not by time. Only some
   * subjects are hydrated, so `subjectUris` can list more, and this can hold
   * just `content`. `getActivityGroupLayout` decides what shows below
   * `content`'s card. Unset for livestreams, which only show in the live now
   * row.
   */
  groupItems?: ActivityGroupItem[]
  indexedAt: string
  content: AtmosphereContent
  related: RelatedActivity[]
  /** Hidden cards are already dropped, so any blur here can be revealed. */
  moderation: ModerationUI
}

export type ActivityGroupItem = {
  /** The subject record, as in `subjectUris`. */
  uri: AtUriString
  content: AtmosphereContent
  moderation: ModerationUI
}

type ActivityWarningRow = {
  kind: 'warning'
  key: string
  reason: 'unsupported-entry' | 'unexpected-content' | 'missing-actor'
}

export type ActivityRow = ActivityCardRow | ActivityWarningRow

export function toActivityRows(
  page: TimelinePage,
  pageIndex: number,
  moderationOpts: ModerationOpts,
): ActivityRow[]
export function toViewContent(
  view: SubjectView | undefined,
): AtmosphereContent | undefined
export function moderateActivity(
  content: AtmosphereContent,
  actor: Profile | undefined,
  opts: ModerationOpts,
  imagePost?: app.bsky.feed.defs.PostView,
): ModerationUI
