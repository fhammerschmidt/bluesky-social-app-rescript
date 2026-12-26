import {type UnreadCheck} from './types'

interface ApiContext {
  /** Marks notifications as seen on the server, up to seenAt. */
  markAllRead: (opts: {seenAt: Date}) => Promise<void>
}

export function Provider(props: React.PropsWithChildren): React.ReactNode
export const make: typeof Provider
export function useUnreadNotifications(): string
export function useLastUnreadCheck(): UnreadCheck | undefined
export function useUnreadNotificationsApi(): ApiContext
