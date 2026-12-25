module Q = Bindings.ReactQuery
module Client = RescriptAtproto.Client
module Types = InboxModerationTypes
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type account = {did: string}
type session = {currentAccount: Nullable.t<account>, hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/session")
external useFirstPartyProxyClient: unit => Client.t = "useFirstPartyProxyClient"

@module("#/state/session")
external useLabelerProxyClient: option<string> => Client.t = "useLabelerProxyClient"

let didOfAccount = account => account->Nullable.toOption->Option.map(account => account.did)
let accountDid = session => didOfAccount(session.currentAccount)
let enabled = (session, did) => session.hasSession && JsValue.isTruthy(did)
@module("#/lib/constants") external modProxyService: string = "MOD_PROXY_SERVICE"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external thirtySeconds: float = "THIRTY"
type key = (string, dict<unknown>, dict<unknown>)

@module("#/state/queries/util")
external createQueryKey: (string, dict<unknown>) => key = "createQueryKey"

let queryKey = args => createQueryKey("moderation-inbox", args)
let service = moderationService => {Client.service: `${moderationService}#atproto_labeler`}
let firstPartyService = () => {Client.service: modProxyService}

type filter = [#all | #pending | #resolved | #unread]
type listParams = {filter: filter, limit: int, cursor: option<string>}
type reportsPage = {reports: array<Types.reportRow>, cursor: option<string>}
type subjectsPage = {subjects: array<Types.actionedSubject>, cursor: option<string>}
type reportParams = {id: float}

type report = {
  id: float,
  src: string,
  subject: Types.subject,
  record: unknown,
  status: string,
  createdAt: string,
  updatedAt: string,
  reasonType: string,
  reason?: string,
  accountStatus: Nullable.t<Types.accountStatus>,
  subjectStatus: Nullable.t<Types.subjectStatus>,
}

type reportData = {report: report, resolution: Nullable.t<Types.resolution>}
type reportQueryParams = {moderationService?: string, id?: float}
type subjectQueryParams = {moderationService?: string, subject?: string}
type subjectPageParams = {subject: string, limit: int, cursor: option<string>}
type empty = {}

type accountStatus = {
  src: string,
  standing: string,
  expiresAt?: string,
  updatedAt: string,
  enforcement: Nullable.t<Types.enforcement>,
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
type appealInput = {subject: Types.subject, reason?: string, action?: AccountActions.reference}

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external listReports: Client.method<listParams, reportsPage> = "listReports"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external getReport: Client.method<reportParams, reportData> = "getReport"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external listActionedSubjects: Client.method<listParams, subjectsPage> = "listActionedSubjects"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external getAccountStatus: Client.method<empty, accountStatus> = "getAccountStatus"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external getActionedSubject: Client.method<subjectPageParams, Types.detail> = "getActionedSubject"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appealActionedSubject: Client.method<appealInput, Types.actionedSubject> =
  "appealActionedSubject"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external getUnreadCount: Client.method<empty, unreadData> = "getUnreadCount"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external getNotificationPreferences: Client.method<empty, preferencesData> =
  "getNotificationPreferences"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external putNotificationPreferences: Client.method<preferenceInput, preferencesData> =
  "putNotificationPreferences"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external updateSeen: Client.method<seenInput, seenData> = "updateSeen"

@module("#/lib/strings/errors")
external isNetworkError: Bindings.JsPromise.reason => bool = "isNetworkError"

@module("#/lib/xrpc-error")
external matchXrpcError: (Bindings.JsPromise.reason, Client.method<'a, 'b>) => option<string> =
  "matchXrpcError"

type safeLog = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

let useModerationInboxReportsQuery = filter => {
  let client = useFirstPartyProxyClient()
  let session = useSession()
  let did = accountDid(session)
  Q.useInfiniteQuery({
    queryKey: queryKey(
      dict{
        "did": JsValue.toUnknown(did),
        "endpoint": JsValue.toUnknown("reports"),
        "filter": JsValue.toUnknown(filter),
      },
    ),
    queryFn: async ({pageParam}) =>
      await Client.callWithService(
        client,
        listReports,
        {filter, limit: 100, cursor: pageParam},
        firstPartyService(),
      ),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    staleTime: oneMinute,
    enabled: enabled(session, did),
  })
}

let useModerationInboxReportQuery = ({?moderationService, ?id}: reportQueryParams) => {
  let client = useLabelerProxyClient(moderationService)
  let session = useSession()
  let did = accountDid(session)
  Q.useEnabledStaleQuery({
    queryKey: queryKey(
      dict{
        "did": JsValue.toUnknown(did),
        "endpoint": JsValue.toUnknown("report"),
        "moderationService": JsValue.toUnknown(moderationService),
        "id": JsValue.toUnknown(id),
      },
    ),
    queryFn: async () =>
      switch (moderationService, id) {
      | (Some(moderationService), Some(id)) if JsValue.isTruthy(moderationService) =>
        await Client.callWithService(client, getReport, {id: id}, service(moderationService))
      | _ => JsError.throwWithMessage("Missing moderation service or report ID")
      },
    staleTime: oneMinute,
    enabled: enabled(session, did) && JsValue.isTruthy(moderationService) && Option.isSome(id),
  })
}

let useModerationInboxActionedSubjectsQuery = filter => {
  let client = useFirstPartyProxyClient()
  let session = useSession()
  let did = accountDid(session)
  Q.useInfiniteQuery({
    queryKey: queryKey(
      dict{
        "did": JsValue.toUnknown(did),
        "endpoint": JsValue.toUnknown("actionedSubjects"),
        "filter": JsValue.toUnknown(filter),
      },
    ),
    queryFn: async ({pageParam}) =>
      await Client.callWithService(
        client,
        listActionedSubjects,
        {filter, limit: 30, cursor: pageParam},
        firstPartyService(),
      ),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    staleTime: oneMinute,
    enabled: enabled(session, did),
  })
}

let useModerationInboxAccountStatusQuery = () => {
  let client = useFirstPartyProxyClient()
  let session = useSession()
  let did = accountDid(session)
  Q.useEnabledStaleQuery({
    queryKey: queryKey(
      dict{"did": JsValue.toUnknown(did), "endpoint": JsValue.toUnknown("accountStatus")},
    ),
    queryFn: async () =>
      await Client.callWithService(client, getAccountStatus, {}, firstPartyService()),
    staleTime: oneMinute,
    enabled: enabled(session, did),
  })
}

let useModerationInboxSubjectQuery = ({?moderationService, ?subject}: subjectQueryParams) => {
  let client = useLabelerProxyClient(moderationService)
  let session = useSession()
  let did = accountDid(session)
  Q.useInfiniteQuery({
    queryKey: queryKey(
      dict{
        "did": JsValue.toUnknown(did),
        "endpoint": JsValue.toUnknown("subject"),
        "moderationService": JsValue.toUnknown(moderationService),
        "subject": JsValue.toUnknown(subject),
      },
    ),
    queryFn: async ({pageParam}) =>
      switch (moderationService, subject) {
      | (Some(moderationService), Some(subject))
        if JsValue.isTruthy(moderationService) && JsValue.isTruthy(subject) =>
        await Client.callWithService(
          client,
          getActionedSubject,
          {subject, limit: 50, cursor: pageParam},
          service(moderationService),
        )
      | _ => JsError.throwWithMessage("Missing moderation service or subject")
      },
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    staleTime: oneMinute,
    enabled: enabled(session, did) &&
    JsValue.isTruthy(moderationService) &&
    JsValue.isTruthy(subject),
  })
}

let useAppealModerationInboxSubjectMutation = moderationService => {
  let client = useLabelerProxyClient(Some(moderationService))
  Q.useErrorVariableMutation({
    mutationFn: async input =>
      await Client.callWithService(
        client,
        appealActionedSubject,
        input,
        service(moderationService),
      ),
    onError: error => {
      if !isNetworkError(error) && !JsValue.isTruthy(matchXrpcError(error, appealActionedSubject)) {
        logError("Could not submit moderation inbox appeal", {safeMessage: error})
      }
    },
  })
}

// These narrow representations preserve full cached page/data object spread,
// including enumerable symbol properties and all unmodelled server fields.
external pageFields: Types.detail => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => Types.detail = "%identity"
external dataFields: Q.infiniteData<Types.detail> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => Q.infiniteData<Types.detail> = "%identity"

let useModerationInboxCacheMutation = () => {
  let queryClient = Q.useQueryClient()
  let {currentAccount} = useSession()
  let key = queryKey(dict{"did": JsValue.toUnknown(didOfAccount(currentAccount))})
  async (updatedSubject: option<Types.actionedSubject>) => {
    switch updatedSubject {
    | Some(updatedSubject) if JsValue.isTruthy(updatedSubject) =>
      let subject = if (
        Types.hasDid(updatedSubject.Types.subject) &&
        typeof(Bindings.JsObject.get(JsValue.toUnknown(updatedSubject.subject), "did")) == #string
      ) {
        Some(Types.did(updatedSubject.subject))
      } else if (
        Types.hasUri(updatedSubject.subject) &&
        typeof(Bindings.JsObject.get(JsValue.toUnknown(updatedSubject.subject), "uri")) == #string
      ) {
        Some(Types.uri(updatedSubject.subject))
      } else {
        None
      }
      switch subject {
      | Some(subject) if JsValue.isTruthy(subject) =>
        let subjectKey = queryKey(
          dict{
            "did": JsValue.toUnknown(didOfAccount(currentAccount)),
            "endpoint": JsValue.toUnknown("subject"),
            "moderationService": JsValue.toUnknown(updatedSubject.src),
            "subject": JsValue.toUnknown(subject),
          },
        )
        await Q.cancelQueries(queryClient, {queryKey: subjectKey})
        Q.setQueriesData(queryClient, {queryKey: subjectKey}, data =>
          switch data {
          | Nullable.Value(data) if JsValue.isTruthy(data) =>
            Nullable.make(
              dataFromFields(
                dict{
                  ...dataFields(data),
                  "pages": JsValue.toUnknown(
                    data.pages->Array.map(page =>
                      pageFromFields(
                        dict{
                          ...pageFields(page),
                          "enforcement": JsValue.toUnknown(updatedSubject.enforcement),
                          "appeal": JsValue.toUnknown(updatedSubject.appeal),
                          "availableActions": JsValue.toUnknown(updatedSubject.availableActions),
                          "isRead": JsValue.toUnknown(updatedSubject.isRead),
                          "updatedAt": JsValue.toUnknown(updatedSubject.updatedAt),
                        },
                      )
                    ),
                  ),
                },
              ),
            )
          | _ => data
          }
        )->ignore
      | _ => ()
      }
    | _ => ()
    }
    await Q.invalidateQueries(queryClient, {queryKey: key})
    ()
  }
}

let useModerationInboxUnreadCountQuery = () => {
  let client = useFirstPartyProxyClient()
  let session = useSession()
  let did = accountDid(session)
  Q.useEnabledStaleQuery({
    queryKey: queryKey(
      dict{"did": JsValue.toUnknown(did), "endpoint": JsValue.toUnknown("unreadCount")},
    ),
    queryFn: async () =>
      await Client.callWithService(client, getUnreadCount, {}, firstPartyService()),
    staleTime: thirtySeconds,
    enabled: enabled(session, did),
  })
}

let useModerationInboxNotificationPreferencesQuery = () => {
  let client = useFirstPartyProxyClient()
  let session = useSession()
  let did = accountDid(session)
  Q.useEnabledStaleQuery({
    queryKey: queryKey(
      dict{"did": JsValue.toUnknown(did), "endpoint": JsValue.toUnknown("notificationPreferences")},
    ),
    queryFn: async () =>
      await Client.callWithService(client, getNotificationPreferences, {}, firstPartyService()),
    staleTime: oneMinute,
    enabled: enabled(session, did),
  })
}

let useUpdateModerationInboxNotificationPreferencesMutation = () => {
  let {translate: l} = Lingui.useLingui()
  let client = useFirstPartyProxyClient()
  let queryClient = Q.useQueryClient()
  let session = useSession()
  let key = queryKey(
    dict{
      "did": JsValue.toUnknown(accountDid(session)),
      "endpoint": JsValue.toUnknown("notificationPreferences"),
    },
  )
  Q.useSimpleOptimisticMutation({
    mutationFn: async preferences =>
      await Client.callWithService(
        client,
        putNotificationPreferences,
        preferences,
        firstPartyService(),
      ),
    onMutate: async () => {
      await Q.cancelQueries(queryClient, {queryKey: key})
      ()
    },
    onSuccess: data => {Q.setQueryData(queryClient, key, data)->ignore},
    onError: error => {
      if !isNetworkError(error) {
        logError("Could not update moderation inbox notification settings", {safeMessage: error})
      }
      showToast(l(Lingui.msgTag`Could not update notification settings`), {kind: #error})
    },
  })
}

let useUpdateModerationInboxSeenMutation = options => {
  let silent = switch options {
  | Some({?silent}: seenOptions) => silent->Option.getOr(false)
  | None => false
  }
  let {translate: l} = Lingui.useLingui()
  let client = useFirstPartyProxyClient()
  let queryClient = Q.useQueryClient()
  let session = useSession()
  let key = queryKey(dict{"did": JsValue.toUnknown(accountDid(session))})
  Q.useAsyncSuccessErrorMutation({
    mutationFn: async input =>
      await Client.callWithService(client, updateSeen, input, firstPartyService()),
    onSuccess: async (_data, _variables) => {
      await Q.invalidateQueries(queryClient, {queryKey: key})
      ()
    },
    onError: _ =>
      if !silent {
        showToast(l(Lingui.msgTag`Failed to mark as read. Please try again.`), {kind: #error})
      },
  })
}

@module("#/lib/xrpc-error")
external matchUnknownError: (unknown, Client.method<'params, 'result>) => option<string> =
  "matchXrpcError"

let isReportNotFound = error => matchUnknownError(error, getReport) === Some("NotFound")

let isSubjectNotFound = error => matchUnknownError(error, getActionedSubject) === Some("NotFound")
let appealErrorCode = error => matchUnknownError(error, appealActionedSubject)
