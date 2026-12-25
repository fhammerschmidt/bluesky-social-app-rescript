type filter = [#all | #pending | #resolved | #unread]
type reportsPage = {reports: array<InboxModerationTypes.reportRow>, cursor: option<string>}
type subjectsPage = {subjects: array<InboxModerationTypes.actionedSubject>, cursor: option<string>}

type report = {
  id: float,
  src: string,
  subject: InboxModerationTypes.subject,
  record: unknown,
  status: string,
  createdAt: string,
  updatedAt: string,
  reasonType: string,
  reason?: string,
  accountStatus: Nullable.t<InboxModerationTypes.accountStatus>,
  subjectStatus: Nullable.t<InboxModerationTypes.subjectStatus>,
}

type reportData = {report: report, resolution: Nullable.t<InboxModerationTypes.resolution>}
type reportQueryParams = {moderationService?: string, id?: float}
type subjectQueryParams = {moderationService?: string, subject?: string}

type accountStatus = {
  src: string,
  standing: string,
  expiresAt?: string,
  updatedAt: string,
  enforcement: Nullable.t<InboxModerationTypes.enforcement>,
  hasActiveStrikes?: bool,
}

type unreadCounts = {total: float, reports?: float, subjects?: float, accountStatus?: float}
type unreadData = {unreadCounts: unreadCounts}
type preferences = {labels: bool, account: bool, reports: bool}
type preferencesData = {preferences: preferences}
type preferenceInput = {labels?: bool, account?: bool, reports?: bool}
type seenOptions = {silent?: bool}
type seenInput = {seenAt?: string, sections: array<string>}
type seenData = {seenAt: string}

type appealInput = {
  subject: InboxModerationTypes.subject,
  reason?: string,
  action?: AccountActions.reference,
}

let useModerationInboxReportsQuery: filter => Bindings.ReactQuery.infiniteQueryResult<reportsPage>

let useModerationInboxReportQuery: reportQueryParams => Bindings.ReactQuery.observedQueryResult<
  reportData,
>

let useModerationInboxActionedSubjectsQuery: filter => Bindings.ReactQuery.infiniteQueryResult<
  subjectsPage,
>

let useModerationInboxAccountStatusQuery: unit => Bindings.ReactQuery.observedQueryResult<
  accountStatus,
>

let useModerationInboxSubjectQuery: subjectQueryParams => Bindings.ReactQuery.infiniteQueryResult<
  InboxModerationTypes.detail,
>

let useAppealModerationInboxSubjectMutation: string => Bindings.ReactQuery.variableMutationResult<
  appealInput,
  InboxModerationTypes.actionedSubject,
>

let useModerationInboxCacheMutation: unit => option<
  InboxModerationTypes.actionedSubject,
> => promise<unit>

let useModerationInboxUnreadCountQuery: unit => Bindings.ReactQuery.observedQueryResult<unreadData>

let useModerationInboxNotificationPreferencesQuery: unit => Bindings.ReactQuery.observedQueryResult<
  preferencesData,
>

let useUpdateModerationInboxNotificationPreferencesMutation: unit => Bindings.ReactQuery.variableMutationResult<
  preferenceInput,
  preferencesData,
>

let useUpdateModerationInboxSeenMutation: option<
  seenOptions,
> => Bindings.ReactQuery.variableMutationResult<seenInput, seenData>

let isReportNotFound: unknown => bool

let isSubjectNotFound: unknown => bool
let appealErrorCode: unknown => option<string>
