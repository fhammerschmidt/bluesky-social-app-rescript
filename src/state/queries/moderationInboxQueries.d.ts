import {type DidString} from '@atproto/syntax'
import {
  type InfiniteData,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type tools} from '#/lexicons'
type ReportsFilter = NonNullable<
  tools.ozone.inbox.listReports.$Params['filter']
>
type ActionedSubjectsFilter = NonNullable<
  tools.ozone.inbox.listActionedSubjects.$Params['filter']
>
export function useModerationInboxReportsQuery(
  filter: ReportsFilter,
): UseInfiniteQueryResult<
  InfiniteData<tools.ozone.inbox.listReports.$OutputBody>
>
export function useModerationInboxReportQuery(params: {
  moderationService?: DidString
  id?: number
}): UseQueryResult<tools.ozone.inbox.getReport.$OutputBody>
export function useModerationInboxActionedSubjectsQuery(
  filter: ActionedSubjectsFilter,
): UseInfiniteQueryResult<
  InfiniteData<tools.ozone.inbox.listActionedSubjects.$OutputBody>
>
export function useModerationInboxAccountStatusQuery(): UseQueryResult<tools.ozone.inbox.getAccountStatus.$OutputBody>
export function useModerationInboxSubjectQuery(params: {
  moderationService?: DidString
  subject?: tools.ozone.inbox.getActionedSubject.$Params['subject']
}): UseInfiniteQueryResult<
  InfiniteData<tools.ozone.inbox.getActionedSubject.$OutputBody>
>
export function useAppealModerationInboxSubjectMutation(
  moderationService: DidString,
): UseMutationResult<
  tools.ozone.inbox.appealActionedSubject.$OutputBody,
  Error,
  tools.ozone.inbox.appealActionedSubject.$InputBody
>
export function useModerationInboxCacheMutation(): (
  updatedSubject?: tools.ozone.inbox.appealActionedSubject.$OutputBody,
) => Promise<void>
export function useModerationInboxUnreadCountQuery(): UseQueryResult<tools.ozone.inbox.getUnreadCount.$OutputBody>
export function useModerationInboxNotificationPreferencesQuery(): UseQueryResult<tools.ozone.inbox.getNotificationPreferences.$OutputBody>
export function useUpdateModerationInboxNotificationPreferencesMutation(): UseMutationResult<
  tools.ozone.inbox.putNotificationPreferences.$OutputBody,
  Error,
  tools.ozone.inbox.putNotificationPreferences.$InputBody
>
export function useUpdateModerationInboxSeenMutation(options?: {
  silent?: boolean
}): UseMutationResult<
  tools.ozone.inbox.updateSeen.$OutputBody,
  Error,
  tools.ozone.inbox.updateSeen.$InputBody
>

export function isReportNotFound(error: unknown): boolean

export function isSubjectNotFound(error: unknown): boolean
export function appealErrorCode(error: unknown): string | undefined
