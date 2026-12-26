import {type DidString} from '@atproto/syntax'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {
  type ActorGroup,
  type NonEmptyArray,
  type NotificationView,
} from '#/state/queries/notifications/grouped/types'
import {type app} from '#/lexicons'

type ProfileView = app.bsky.actor.defs.ProfileViewDetailed

/**
 * A notification that can be from a group of people, e.g. everyone who liked
 * a post.
 */
export type GroupNotificationView = Extract<
  NotificationView,
  {
    type:
      | 'like'
      | 'repost'
      | 'likeViaRepost'
      | 'repostViaRepost'
      | 'generatorLike'
      | 'follow'
      | 'subscribedPost'
  }
>

/**
 * The people in a group notification.
 */
export type NotificationGroup = ActorGroup & {
  /**
   * How many people the group is from, including any without a resolved
   * profile.
   */
  count: number
}

/**
 * Everyone in a group notification, with the actors it resolved first.
 *
 * A subscribed post group lists each author once. It only has the authors
 * whose profile and post both resolved, and its `count` counts posts, so
 * those authors are everyone.
 */
export declare function getNotificationGroup(
  notification: GroupNotificationView,
): NotificationGroup

/**
 * How many actors "Show more" loads at once, the most
 * `app.bsky.actor.getProfiles` accepts.
 */
export declare const GROUP_ACTORS_PAGE_SIZE: 25

/**
 * One page of a group's actors, loaded beyond those its notification
 * resolved.
 */
export type GroupActorsPage = {
  /**
   * Every DID requested, including any that didn't come back, e.g. deleted
   * or taken down accounts, so that they're never requested again.
   */
  dids: DidString[]
  /**
   * The profiles that came back, in the order they were requested.
   */
  profiles: ProfileView[]
}

/**
 * The actors in a group that hydration couldn't resolve, newest first.
 */
export declare function getUnresolvedActorDids(group: ActorGroup): DidString[]

/**
 * The DIDs for the next page: the first unresolved ones that no page has
 * requested yet. Empty once every one has been.
 */
export declare function getNextActorDids(
  unresolvedDids: DidString[],
  pages: GroupActorsPage[],
): DidString[]

/**
 * Builds a page from a `getProfiles` response, putting the profiles back in
 * the order requested.
 */
export declare function createGroupActorsPage(
  dids: DidString[],
  profiles: ProfileView[],
): GroupActorsPage

/**
 * The loaded actors to show, in order, with the same list-time moderation as
 * the notification's own actors. Only those still unresolved in the
 * notification are kept, so none repeat its actors even if it has changed
 * since they loaded.
 */
export declare function selectLoadedActors(
  pages: GroupActorsPage[],
  unresolvedDids: DidString[],
  moderationOpts: ModerationOpts | undefined,
): ProfileView[]
