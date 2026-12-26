type record = ThreadgatePolicy.record
type view = PostPresentationUi.threadgateView
type recordOptions = {postUri: Nullable.t<string>, initialData: Nullable.t<record>}
type viewOptions = {postUri: Nullable.t<string>, initialData: Nullable.t<view>}
type allowInput = {postUri: string, allow: array<ThreadgateTypes.setting>}
type visibilityInput = {postUri: string, replyUri: string, action: [#hide | #show]}
let threadgateRecordQueryKeyRoot: string
let createThreadgateRecordQueryKey: string => array<string>
let useThreadgateRecordQuery: option<recordOptions> => ReactQuery.fullQueryResult<Null.t<record>>
let threadgateViewQueryKeyRoot: string
let createThreadgateViewQueryKey: string => array<string>
let useThreadgateViewQuery: option<viewOptions> => ReactQuery.fullQueryResult<Null.t<view>>
let useSetThreadgateAllowMutation: unit => ReactQuery.variableMutationResult<allowInput, unit>

let useToggleReplyVisibilityMutation: unit => ReactQuery.variableMutationResult<
  visibilityInput,
  unit,
>

let createThreadgateRecord: ThreadgatePolicy.createInput => record
let mergeThreadgateRecords: (record, ThreadgatePolicy.mergeInput) => record

let threadgateAllowUISettingToAllowRecordValue: array<ThreadgateTypes.setting> => option<
  ThreadgateTypes.rules,
>

let threadgateRecordToAllowUISetting: Nullable.t<record> => array<ThreadgateTypes.setting>
let threadgateViewToAllowUISetting: Nullable.t<view> => array<ThreadgateTypes.setting>
let \"MAX_HIDDEN_REPLIES": float
let getThreadgateRecord: ThreadgateRecordApi.request => promise<Null.t<record>>
let writeThreadgateRecord: ThreadgateRecordApi.writeRequest => promise<unit>

let upsertThreadgate: (
  ThreadgateRecordApi.request,
  Null.t<record> => promise<Nullable.t<record>>,
) => promise<unit>

let updateThreadgateAllow: ThreadgateRecordApi.updateRequest => promise<unit>
let validateThreadgateRecordOrThrow: record => unit
type errorConstructor = JsObject.constructor<option<string>, JsError.t>
let \"MaxHiddenRepliesError": errorConstructor
let \"InvalidInteractionSettingsError": errorConstructor
