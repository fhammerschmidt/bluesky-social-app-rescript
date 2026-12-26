import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type app} from '#/lexicons'
import {type NotificationView} from './types'

/**
 * Notification actors are basic views, but actors loaded with "Show more"
 * come from `getProfiles`, which returns detailed ones.
 */
type ProfileView =
  app.bsky.actor.defs.ProfileViewBasic | app.bsky.actor.defs.ProfileViewDetailed

/**
 * What the list-time moderation rules depend on, besides the notification.
 */
export type NotificationModerationArgs = {
  /**
   * When unset, only the rules that don't need preferences apply (hideable
   * offenses and threadgate-hidden replies).
   */
  moderationOpts: ModerationOpts | undefined
  /**
   * Replies the viewer has hidden with a threadgate.
   */
  hiddenReplyUris: ReadonlySet<string>
}

/**
 * The list-time moderation rules for one grouped notification: whether it
 * belongs in the list at all, and which of its actors or items do. This is
 * separate from render-time moderation (blurs, alerts, hidden names), which
 * each row applies itself.
 *
 * Returns the same object when nothing is hidden, a copy with the hidden
 * actors or items removed when only some are, or `undefined` when the whole
 * notification should be dropped. Views are never copied.
 */
export declare function moderateNotification(
  notification: NotificationView,
  {moderationOpts, hiddenReplyUris}: NotificationModerationArgs,
): NotificationView | undefined

/**
 * Whether an actor is left out of notification lists. Mirrors the actor rules
 * of the legacy `shouldFilterNotif`: hideable offenses are always hidden,
 * otherwise anyone the viewer follows is kept.
 */
export declare function isActorHidden(
  actor: ProfileView,
  moderationOpts: ModerationOpts | undefined,
): boolean
