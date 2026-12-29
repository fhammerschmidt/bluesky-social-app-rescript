import type * as Notifications from 'expo-notifications'

import {type ModerationPushPayload} from '#/lib/notifications/moderationPush'

export type NotificationReason =
  | 'like'
  | 'repost'
  | 'follow'
  | 'mention'
  | 'reply'
  | 'quote'
  | 'chat-message'
  | 'chat-reaction'
  | 'chat-added-to-group'
  | 'chat-removed-from-group'
  | 'chat-join-request-rejected'
  | 'starterpack-joined'
  | 'like-via-repost'
  | 'repost-via-repost'
  | 'verified'
  | 'unverified'
  | 'subscribed-post'
  | 'moderation-inbox'

type ChatNotificationReason = Extract<NotificationReason, `chat-${string}`>

/**
 * Manually overridden type, but retains the possibility of
 * `notification.request.trigger.payload` being `undefined`, as specified in
 * the source types.
 */
export type NotificationPayload =
  | undefined
  | {
      reason: Exclude<
        NotificationReason,
        ChatNotificationReason | 'moderation-inbox'
      >
      uri: string
      subject: string
      recipientDid: string
    }
  | ModerationPushPayload
  | {
      reason: 'chat-message'
      convoId: string
      messageId: string
      recipientDid: string
    }
  | {
      reason: 'chat-reaction'
      convoId: string
      messageId: string
      recipientDid: string
    }
  | {
      reason:
        | 'chat-added-to-group'
        | 'chat-removed-from-group'
        | 'chat-join-request-rejected'
      convoId: string
      recipientDid: string
    }

export type ChatNotificationPayload = Extract<
  NonNullable<NotificationPayload>,
  {reason: ChatNotificationReason}
>

export function isChatNotificationPayload(
  payload: NonNullable<NotificationPayload>,
): payload is ChatNotificationPayload
export function isModerationNotificationPayload(
  payload: NonNullable<NotificationPayload>,
): payload is ModerationPushPayload
export function useNotificationsHandler(): void
export function storePayloadForAccountSwitch(payload: NotificationPayload): void
export function takeStoredModerationPush(
  did?: string,
): ModerationPushPayload | undefined
export function getNotificationPayload(
  e: Notifications.Notification,
): NotificationPayload | null
export function notificationToURL(payload: NotificationPayload): string | null
