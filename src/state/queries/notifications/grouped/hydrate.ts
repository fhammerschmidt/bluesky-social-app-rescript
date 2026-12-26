import {
  type GroupedNotificationsPage,
  type NonEmptyArray,
  type NotificationView,
} from '#/state/queries/notifications/grouped/types'
import {app} from '#/lexicons'
import * as bsky from '#/types/bsky'
import {getNewestAt} from './GroupedNotificationDates'
import {
  type Context,
  createContext,
  resolveActor,
  resolveActorGroup,
  resolveMultiPost,
  resolveParent,
  resolvePost,
  resolvePostUris,
} from './GroupedNotificationHydration'
import {isNonEmpty} from './GroupedNotificationTypes'

type OutputBody = app.bsky.notification.getGroupedNotifications.$OutputBody
type Group = app.bsky.notification.getGroupedNotifications.Group

const defs = app.bsky.notification.getGroupedNotifications

/**
 * Resolves every DID and at-uri in a `getGroupedNotifications` response
 * against its `relatedViews`, dropping groups that can't be rendered (unknown
 * kinds, missing subjects, no resolvable actors).
 *
 * Views in the result are the original objects from `res`, never copies,
 * since post and profile shadows are keyed by object identity.
 */
export function hydratePage(
  res: OutputBody,
  {viewerDid}: {viewerDid?: string},
): GroupedNotificationsPage {
  const ctx = createContext(res.relatedViews, viewerDid)
  const notifications: NotificationView[] = []
  for (const group of res.groups) {
    const notification = hydrateGroup(group, ctx)
    if (notification) {
      notifications.push(notification)
    }
  }
  return {
    cursor: res.cursor,
    seenAt: res.seenAt,
    notifications,
    newestAt: getNewestAt(res.groups),
  }
}

export {getNewestAt} from './GroupedNotificationDates'

function hydrateGroup(
  group: Group,
  ctx: Context,
): NotificationView | undefined {
  const {kind} = group
  const base = {
    id: group.id,
    isRead: group.isRead,
    indexedAt: group.indexedAt,
    count: group.count,
  }

  if (bsky.isType(defs.likeGroup, kind)) {
    const post = resolvePost(kind.post, ctx)
    const group = resolveActorGroup(kind.items, ctx)
    if (!post || !group) return
    return {...base, type: 'like', post, ...group}
  }

  if (bsky.isType(defs.repostGroup, kind)) {
    const post = resolvePost(kind.post, ctx)
    const group = resolveActorGroup(kind.items, ctx)
    if (!post || !group) return
    return {...base, type: 'repost', post, ...group}
  }

  if (bsky.isType(defs.likeViaRepostGroup, kind)) {
    const post = resolvePost(kind.post, ctx)
    const group = resolveActorGroup(kind.items, ctx)
    if (!post || !group) return
    return {
      ...base,
      type: 'likeViaRepost',
      post,
      viaRepost: kind.viaRepost,
      ...group,
    }
  }

  if (bsky.isType(defs.repostViaRepostGroup, kind)) {
    const post = resolvePost(kind.post, ctx)
    const group = resolveActorGroup(kind.items, ctx)
    if (!post || !group) return
    return {
      ...base,
      type: 'repostViaRepost',
      post,
      viaRepost: kind.viaRepost,
      ...group,
    }
  }

  if (bsky.isType(defs.multiPostLikeGroup, kind)) {
    const multi = resolveMultiPost(kind, ctx)
    return multi && {...base, type: 'multiPostLike', ...multi}
  }

  if (bsky.isType(defs.multiPostRepostGroup, kind)) {
    const multi = resolveMultiPost(kind, ctx)
    return multi && {...base, type: 'multiPostRepost', ...multi}
  }

  if (bsky.isType(defs.multiPostLikeViaRepostGroup, kind)) {
    const multi = resolveMultiPost(kind, ctx)
    return multi && {...base, type: 'multiPostLikeViaRepost', ...multi}
  }

  if (bsky.isType(defs.multiPostRepostViaRepostGroup, kind)) {
    const multi = resolveMultiPost(kind, ctx)
    return multi && {...base, type: 'multiPostRepostViaRepost', ...multi}
  }

  if (bsky.isType(defs.followGroup, kind)) {
    const group = resolveActorGroup(kind.items, ctx)
    if (!group) return
    /*
     * Only attribute the group to a starter pack when every follow came via
     * the same one, otherwise "via <pack>" would be wrong for some actors.
     */
    const packUri = kind.items[0]?.starterPack
    const starterPack =
      packUri && kind.items.every(item => item.starterPack === packUri)
        ? ctx.starterPacks.get(packUri)
        : undefined
    return starterPack
      ? {...base, type: 'follow', ...group, starterPack}
      : {...base, type: 'follow', ...group}
  }

  if (bsky.isType(defs.subscribedPostGroup, kind)) {
    const items = nonEmpty(
      kind.items.flatMap(item => {
        const actor = resolveActor(item.actor, ctx)
        const post = resolvePost(item.post, ctx)
        if (!actor || !post) return []
        return [
          item.parent
            ? {actor, post, parent: resolveParent(item.parent, ctx)}
            : {actor, post},
        ]
      }),
    )
    if (!items) return
    return {
      ...base,
      type: 'subscribedPost',
      items,
      postUris: resolvePostUris(kind.items, ctx),
    }
  }

  if (bsky.isType(defs.generatorLikeGroup, kind)) {
    const generator = ctx.generators.get(kind.generator)
    const group = resolveActorGroup(kind.items, ctx)
    if (!generator || !group) return
    return {...base, type: 'generatorLike', generator, ...group}
  }

  if (bsky.isType(defs.replyNotification, kind)) {
    const post = resolvePost(kind.post, ctx)
    if (!post) return
    return {
      ...base,
      type: 'reply',
      post,
      parent: resolveParent(kind.parent, ctx),
    }
  }

  if (bsky.isType(defs.quoteNotification, kind)) {
    const post = resolvePost(kind.post, ctx)
    if (!post) return
    return kind.parent
      ? {...base, type: 'quote', post, parent: resolveParent(kind.parent, ctx)}
      : {...base, type: 'quote', post}
  }

  if (bsky.isType(defs.mentionNotification, kind)) {
    const post = resolvePost(kind.post, ctx)
    if (!post) return
    return kind.parent
      ? {
          ...base,
          type: 'mention',
          post,
          parent: resolveParent(kind.parent, ctx),
        }
      : {...base, type: 'mention', post}
  }

  if (bsky.isType(defs.followBackNotification, kind)) {
    const actor = resolveActor(kind.actor, ctx)
    if (!actor) return
    const starterPack = kind.starterPack
      ? ctx.starterPacks.get(kind.starterPack)
      : undefined
    return starterPack
      ? {...base, type: 'followBack', actor, starterPack}
      : {...base, type: 'followBack', actor}
  }

  if (bsky.isType(defs.verifiedNotification, kind)) {
    const actor = resolveActor(kind.actor, ctx)
    if (!actor) return
    return {...base, type: 'verified', actor}
  }

  if (bsky.isType(defs.unverifiedNotification, kind)) {
    const actor = resolveActor(kind.actor, ctx)
    if (!actor) return
    return {...base, type: 'unverified', actor}
  }

  if (bsky.isType(defs.starterPackJoinedNotification, kind)) {
    const actor = resolveActor(kind.actor, ctx)
    const starterPack = ctx.starterPacks.get(kind.starterPack)
    if (!actor || !starterPack) return
    return {...base, type: 'starterPackJoined', actor, starterPack}
  }

  if (bsky.isType(defs.contactMatchNotification, kind)) {
    const actor = resolveActor(kind.actor, ctx)
    if (!actor) return
    return {...base, type: 'contactMatch', actor}
  }

  // Unknown kind, which the lexicon tells clients to ignore.
  return undefined
}

function nonEmpty<T>(items: T[]): NonEmptyArray<T> | undefined {
  return isNonEmpty(items) ? items : undefined
}
