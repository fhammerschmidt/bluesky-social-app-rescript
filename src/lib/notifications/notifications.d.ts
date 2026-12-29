import type * as Notifications from 'expo-notifications'
import {type Client} from '@atproto/lex'
export type TemporaryPushClient = {
  client: Client
  service: string
  handle: string
}
export function useRegisterPushToken(): (input: {
  token: Notifications.DevicePushToken
  isAgeRestricted: boolean
}) => Promise<void> | undefined
export function useGetAndRegisterPushToken(): (options?: {
  isAgeRestricted?: boolean
}) => Promise<Notifications.DevicePushToken | undefined>
export function useNotificationsRegistration(): void
export function useRequestNotificationsPermission(): (
  context: 'StartOnboarding' | 'AfterOnboarding' | 'Login' | 'Home',
) => Promise<void>
export function decrementBadgeCount(by: number): Promise<void>
export function resetBadgeCount(): Promise<void>
export function unregisterPushToken(
  clients: TemporaryPushClient[],
): Promise<void>
