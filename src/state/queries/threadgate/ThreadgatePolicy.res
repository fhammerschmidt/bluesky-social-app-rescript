open ThreadgateTypes

type record = PostPresentationUi.threadgateRecord
@get external recordAllow: record => option<rules> = "allow"
@get external recordHiddenReplies: record => option<array<string>> = "hiddenReplies"
@get external recordPost: record => string = "post"
@get external ruleTag: rule => string = "$type"
@get external ruleList: rule => string = "list"

@module("#/lexicons") @scope(("app", "bsky", "feed", "threadgate"))
external mentionRule: LexiconBindings.schema<rule> = "mentionRule"

@module("#/lexicons") @scope(("app", "bsky", "feed", "threadgate"))
external followingRule: LexiconBindings.schema<rule> = "followingRule"

@module("#/lexicons") @scope(("app", "bsky", "feed", "threadgate"))
external listRule: LexiconBindings.schema<rule> = "listRule"

@module("#/lexicons") @scope(("app", "bsky", "feed", "threadgate"))
external followerRule: LexiconBindings.schema<rule> = "followerRule"

external presentSettings: array<option<setting>> => array<setting> = "%identity"

let rulesToSettings = rules =>
  rules
  ->JsArray.map(rule =>
    if LexiconBindings.isType(mentionRule, rule) {
      Some(Mention({}))
    } else if LexiconBindings.isType(followingRule, rule) {
      Some(Following({}))
    } else if LexiconBindings.isType(listRule, rule) {
      Some(List({list: ruleList(rule)}))
    } else if LexiconBindings.isType(followerRule, rule) {
      Some(Followers({}))
    } else {
      None
    }
  )
  ->JsArray.filter(JsValue.isTruthy)
  ->presentSettings

let allowRulesToSettings = allow =>
  switch allow {
  | None => [Everybody({})]
  | Some(rules) if JsArray.rawLength(rules) === 0. => [Nobody({})]
  | Some(rules) => rulesToSettings(rules)
  }

let threadgateRecordToAllowUISetting = threadgate => {
  // Undefined is unrestricted; an empty allow array means replies are disabled.
  // Keep the undefined-only check rather than treating an explicit null as absent.
  if !JsValue.isTruthy(threadgate) || recordAllow(Nullable.getUnsafe(threadgate)) === None {
    [Everybody({})]
  } else {
    let record = Nullable.getUnsafe(threadgate)
    if JsArray.rawLength(Option.getUnsafe(recordAllow(record))) === 0.0 {
      [Nobody({})]
    } else {
      rulesToSettings(Option.getUnsafe(recordAllow(record)))
    }
  }
}

let threadgateViewToAllowUISetting = view => {
  let threadgate = switch view {
  | Nullable.Value(view)
    if JsValue.isTruthy(view) &&
    LexiconBindings.matches(PostPresentationUi.threadgateSchema, view.PostPresentationUi.record) =>
    Nullable.make(PostPresentationUi.checkedThreadgateRecord(view))
  | _ => Nullable.undefined
  }
  threadgateRecordToAllowUISetting(threadgate)
}

@obj external newRule: (~$type: string) => rule = ""
@obj external newListRule: (~$type: string, ~list: string) => rule = ""

let threadgateAllowUISettingToAllowRecordValue = settings =>
  if JsValue.isTruthy(JsArray.findRaw(settings, setting => kind(setting) === "everybody")) {
    None
  } else {
    let allow = []
    if !JsValue.isTruthy(JsArray.findRaw(settings, setting => kind(setting) === "nobody")) {
      for setting of Array.asIterable(settings) {
        switch setting {
        | Mention(_) =>
          allow->Array.push(newRule(~$type="app.bsky.feed.threadgate#mentionRule"))->ignore
        | Following(_) =>
          allow->Array.push(newRule(~$type="app.bsky.feed.threadgate#followingRule"))->ignore
        | Followers(_) =>
          allow->Array.push(newRule(~$type="app.bsky.feed.threadgate#followerRule"))->ignore
        | List({list}) =>
          allow->Array.push(newListRule(~$type="app.bsky.feed.threadgate#listRule", ~list))->ignore
        | _ => ()
        }
      }
    }
    Some(allow)
  }

type createInput = {
  post: option<string>,
  allow: option<rules>,
  hiddenReplies: option<array<string>>,
}

@get external inputPost: createInput => option<string> = "post"
@get external inputAllow: createInput => option<rules> = "allow"
@get external inputHidden: createInput => option<array<string>> = "hiddenReplies"

@obj
external makeRecord: (
  ~$type: string,
  ~post: string,
  ~createdAt: string,
  ~allow: option<rules>,
  ~hiddenReplies: array<string>,
) => record = ""

let createThreadgateRecord = input => {
  if !JsValue.isTruthy(inputPost(input)) {
    JsExn.throw(JsError.make("Cannot create a threadgate record without a post URI"))
  }
  makeRecord(
    ~$type="app.bsky.feed.threadgate",
    ~post=Option.getUnsafe(inputPost(input)),
    ~createdAt=RescriptAtproto.Syntax.toDatetimeString(Date.make()),
    ~allow=inputAllow(input),
    ~hiddenReplies={
      let hidden = inputHidden(input)
      JsValue.isTruthy(hidden) ? Option.getUnsafe(hidden) : []
    },
  )
}

type mergeInput = {allow: option<rules>, hiddenReplies: option<array<string>>}
@get external nextAllow: mergeInput => option<rules> = "allow"
@get external nextHidden: mergeInput => option<array<string>> = "hiddenReplies"

let append = (dest, source) =>
  if JsValue.isTruthy(source) {
    for value of Array.asIterable(Option.getUnsafe(source)) {
      dest->Array.push(value)->ignore
    }
  }

let mergeThreadgateRecords = (prev, next) => {
  let allow = if JsValue.isTruthy(recordAllow(prev)) || JsValue.isTruthy(nextAllow(next)) {
    let combined = []
    append(combined, recordAllow(prev))
    append(combined, nextAllow(next))
    Some(
      combined->JsArray.filterWithSource((value, index, source) =>
        source->Array.findIndex(candidate => ruleTag(candidate) === ruleTag(value)) === index
      ),
    )
  } else {
    None
  }
  let hidden = []
  append(hidden, recordHiddenReplies(prev))
  append(hidden, nextHidden(next))
  let hiddenReplies = hidden->Set.fromArray->Set.toArray
  createThreadgateRecord({post: Some(recordPost(prev)), allow, hiddenReplies: Some(hiddenReplies)})
}
