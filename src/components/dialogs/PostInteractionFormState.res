module Policy = PostgatePolicy

type result = {
  quotesEnabled: bool,
  onChangeQuotesEnabled: bool => unit,
  noOneCanReply: bool,
  everyoneCanReply: bool,
  numberOfListsSelected: float,
  toggleGroupValues: array<string>,
  toggleGroupOnChange: array<string> => unit,
}

@get external rawRules: Policy.record => Nullable.t<Policy.rules> = "embeddingRules"
@get external ruleTag: Policy.rule => string = "$type"
external disableRule: {"$type": string} => Policy.rule = "%identity"
// The create-record helper intentionally accepts a copied open record with
// overridden embeddingRules, preserving any other source fields/getters.
external copiedCreateInput: Policy.record => Policy.createInput = "%identity"
@module("#/env") external isNative: bool = "IS_NATIVE"
@obj external withRules: (~embeddingRules: Policy.rules) => dict<unknown> = ""

let quoteRecord = (postgate, enabled) => {
  let input = if isNative {
    JsObject.copyWithOverrides(
      postgate,
      withRules(~embeddingRules=enabled ? [] : [disableRule(Policy.embeddingRules["disableRule"])]),
    )
  } else {
    let input = JsObject.omitOwnEnumerable(postgate, [])
    Dict.set(
      input,
      "embeddingRules",
      JsValue.toUnknown(enabled ? [] : [disableRule(Policy.embeddingRules["disableRule"])]),
    )
    input
  }
  Policy.createPostgateRecord(copiedCreateInput(input))
}

let disableRuleMatches = rule => ruleTag(rule) === Policy.embeddingRules["disableRule"]["$type"]
let findNobody = setting => ThreadgateTypes.kind(setting) === "nobody"
let findEverybody = setting => ThreadgateTypes.kind(setting) === "everybody"
let isList = setting => ThreadgateTypes.kind(setting) === "list"
// Preserve the original TS assertion for unexpected values at this raw UI
// boundary; real Toggle names come from the three known rules or list URIs.
@obj external rawSetting: (~\"type": string) => ThreadgateTypes.setting = ""

let settingsFromValues = values => {
  let settings = []
  if JsArray.rawLength(values) === 0.0 {
    settings->Array.push(ThreadgateTypes.Everybody({}))->ignore
  } else {
    for value of Array.asIterable(values) {
      let setting = if value->String.startsWith("list:") {
        ThreadgateTypes.List({list: value->JsString.sliceFrom(5.0)})
      } else {
        switch value {
        | "followers" => Followers({})
        | "following" => Following({})
        | "mention" => Mention({})
        | _ => rawSetting(~\"type"=value)
        }
      }
      settings->Array.push(setting)->ignore
    }
  }
  settings
}

let useFormState =
  @directive("'use memo'") (postgate, onChangePostgate, settings, onChangeSettings) => {
    let initialQuotePermission = !(
      JsValue.isTruthy(rawRules(postgate)) &&
      JsValue.isTruthy(JsArray.findRaw(Nullable.getUnsafe(rawRules(postgate)), disableRuleMatches))
    )
    let (quotesEnabled, setQuotesEnabled) = ReactState.useBoolState(initialQuotePermission)
    let onChangeQuotesEnabled = enabled => {
      setQuotesEnabled(enabled)
      onChangePostgate(quoteRecord(postgate, enabled))->ignore
    }
    let noOneCanReply = JsValue.isTruthy(JsArray.findRaw(settings, findNobody))
    let everyoneCanReply = JsValue.isTruthy(JsArray.findRaw(settings, findEverybody))
    let selectedLists = JsArray.filter(settings, isList)
    let numberOfListsSelected = JsArray.rawLength(selectedLists)
    let toggleGroupValues = PostInteractionPolicy.getToggleGroupValues(settings)
    let toggleGroupOnChange = values => onChangeSettings(settingsFromValues(values))->ignore
    {
      quotesEnabled,
      onChangeQuotesEnabled,
      noOneCanReply,
      everyoneCanReply,
      numberOfListsSelected,
      toggleGroupValues,
      toggleGroupOnChange,
    }
  }
