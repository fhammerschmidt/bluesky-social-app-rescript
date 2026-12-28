import {type ReactNode} from 'react'

import {type NotificationOf} from '../types'
export function LikeNotification(props: {
  notification: NotificationOf<'like'>
}): ReactNode
export function RepostNotification(props: {
  notification: NotificationOf<'repost'>
}): ReactNode
export function LikeViaRepostNotification(props: {
  notification: NotificationOf<'likeViaRepost'>
}): ReactNode
export function RepostViaRepostNotification(props: {
  notification: NotificationOf<'repostViaRepost'>
}): ReactNode
export function GeneratorLikeNotification(props: {
  notification: NotificationOf<'generatorLike'>
}): ReactNode
export function MultiPostLikeNotification(props: {
  notification: NotificationOf<'multiPostLike'>
}): ReactNode
export function MultiPostRepostNotification(props: {
  notification: NotificationOf<'multiPostRepost'>
}): ReactNode
export function MultiPostLikeViaRepostNotification(props: {
  notification: NotificationOf<'multiPostLikeViaRepost'>
}): ReactNode
export function MultiPostRepostViaRepostNotification(props: {
  notification: NotificationOf<'multiPostRepostViaRepost'>
}): ReactNode
export function SubscribedPostNotification(props: {
  notification: NotificationOf<'subscribedPost'>
}): ReactNode
