import {AtUri} from '@atproto/syntax'
import {type InfiniteData, type QueryClient} from '@tanstack/react-query'

import {type GroupActorsPage} from '#/state/queries/notifications/grouped/groupActors'
import {
  groupActorsQueryKeyRoot,
  groupedNotificationsQueryKeyRoot,
} from '#/state/queries/notifications/grouped/GroupedNotificationQueries'
import {
  type GroupedNotificationsPage,
  type NotificationView,
} from '#/state/queries/notifications/grouped/types'
import {
  didOrHandleUriMatches,
  embedViewRecordToPostView,
  getEmbeddedPost,
} from '#/state/queries/util'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export type {
  ActorGroup,
  GroupedNotificationsFeed,
  GroupedNotificationsPage,
  NotificationView,
  NotificationViewType,
  ParentPost,
} from '#/state/queries/notifications/grouped/types'

type ProfileView = app.bsky.actor.defs.ProfileViewBasic
type PostView = app.bsky.feed.defs.PostView

export {
  createGroupActorsQueryKey,
  createGroupedNotificationsQueryKey,
  getGroupedNotificationsTop,
  peekGroupedNotifications,
  refreshGroupedNotifications,
} from './GroupedNotificationQueries'

/**
 * A page as the query caches it.
 */
export type LoadedGroupedNotificationsPage = GroupedNotificationsPage & {
  /**
   * When the page was requested, in ms since the epoch.
   */
  requestedAt: number
}

/**
 * How far a feed has got on the server, from a peek. See
 * `peekGroupedNotifications`.
 */
export type GroupedNotificationsPeek = Pick<
  LoadedGroupedNotificationsPage,
  'requestedAt' | 'newestAt'
>

export {
  useGroupActorsQuery,
  useGroupedNotificationsQuery,
} from './GroupedNotificationHooks'

/**
 * Every post a notification holds, for the shadow and thread caches.
 */
function* postsInNotification(
  notification: NotificationView,
): Generator<PostView, void> {
  switch (notification.type) {
    case 'like':
    case 'repost':
    case 'likeViaRepost':
    case 'repostViaRepost':
      yield notification.post
      break
    case 'reply':
    case 'quote':
    case 'mention':
      yield notification.post
      if (notification.parent?.type === 'post') {
        yield notification.parent.post
      }
      break
    case 'multiPostLike':
    case 'multiPostRepost':
    case 'multiPostLikeViaRepost':
    case 'multiPostRepostViaRepost':
      yield* notification.posts
      break
    case 'subscribedPost':
      for (const item of notification.items) {
        yield item.post
        if (item.parent?.type === 'post') {
          yield item.parent.post
        }
      }
      break
  }
}

/**
 * Every actor a notification holds, excluding post authors.
 */
function* actorsInNotification(
  notification: NotificationView,
): Generator<ProfileView, void> {
  switch (notification.type) {
    case 'like':
    case 'repost':
    case 'likeViaRepost':
    case 'repostViaRepost':
    case 'follow':
    case 'generatorLike':
      yield* notification.actors
      break
    case 'multiPostLike':
    case 'multiPostRepost':
    case 'multiPostLikeViaRepost':
    case 'multiPostRepostViaRepost':
    case 'followBack':
    case 'verified':
    case 'unverified':
    case 'starterPackJoined':
    case 'contactMatch':
      yield notification.actor
      break
    case 'subscribedPost':
      for (const item of notification.items) {
        yield item.actor
      }
      break
  }
}

function* cachedNotifications(
  queryClient: QueryClient,
): Generator<NotificationView, void> {
  const queryDatas = queryClient.getQueriesData<
    InfiniteData<GroupedNotificationsPage>
  >({queryKey: [groupedNotificationsQueryKeyRoot]})
  for (const [_queryKey, queryData] of queryDatas) {
    for (const page of queryData?.pages ?? []) {
      yield* page.notifications
    }
  }
}

export function* findAllPostsInQueryData(
  queryClient: QueryClient,
  uri: string,
): Generator<PostView, void> {
  const atUri = new AtUri(uri)
  for (const notification of cachedNotifications(queryClient)) {
    for (const post of postsInNotification(notification)) {
      if (didOrHandleUriMatches(atUri, post)) {
        yield post
      }
      const quotedPost = getEmbeddedPost(post.embed)
      if (quotedPost && didOrHandleUriMatches(atUri, quotedPost)) {
        yield embedViewRecordToPostView(quotedPost)
      }
    }
  }
}

export function* findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<bsky.profile.AnyProfileView, void> {
  for (const notification of cachedNotifications(queryClient)) {
    for (const actor of actorsInNotification(notification)) {
      if (actor.did === did) {
        yield actor
      }
    }
    for (const post of postsInNotification(notification)) {
      if (post.author.did === did) {
        yield post.author
      }
      const quotedPost = getEmbeddedPost(post.embed)
      if (quotedPost?.author.did === did) {
        yield quotedPost.author
      }
    }
  }
  // Actors loaded by "Show more", so their follow buttons update too
  const groupActorsDatas = queryClient.getQueriesData<
    InfiniteData<GroupActorsPage>
  >({queryKey: [groupActorsQueryKeyRoot]})
  for (const [_queryKey, queryData] of groupActorsDatas) {
    for (const page of queryData?.pages ?? []) {
      for (const profile of page.profiles) {
        if (profile.did === did) {
          yield profile
        }
      }
    }
  }
}
