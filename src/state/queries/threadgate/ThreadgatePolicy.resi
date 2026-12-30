type record = PostPresentationUi.threadgateRecord

type createInput = {
  post: option<string>,
  allow: option<ThreadgateTypes.rules>,
  hiddenReplies: option<array<string>>,
}

type mergeInput = {allow: option<ThreadgateTypes.rules>, hiddenReplies: option<array<string>>}

let threadgateViewToAllowUISetting: Nullable.t<PostPresentationUi.threadgateView> => array<
  ThreadgateTypes.setting,
>

let allowRulesToSettings: option<ThreadgateTypes.rules> => array<ThreadgateTypes.setting>

let threadgateRecordToAllowUISetting: Nullable.t<record> => array<ThreadgateTypes.setting>

let threadgateAllowUISettingToAllowRecordValue: array<ThreadgateTypes.setting> => option<
  ThreadgateTypes.rules,
>

let mergeThreadgateRecords: (record, mergeInput) => record
let createThreadgateRecord: createInput => record

@get external recordAllow: record => option<ThreadgateTypes.rules> = "allow"
@get external recordHiddenReplies: record => option<array<string>> = "hiddenReplies"
