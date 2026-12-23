module V = Bindings.JsValue
module Search = SearchParams

let dateRegex = /^\d{4}-\d{2}-\d{2}/
let whitespace = /\s/

let stripHandleMarker = value =>
  value->String.startsWith("@") ? value->String.slice(~start=1) : value

// Scan UTF-16 code units, preserving quoted phrases and nested parenthesized
// groups. Tokens are contiguous source slices, including unclosed groups.
let tokenizeQuery = raw => {
  let tokens = []
  let i = ref(0)
  let n = raw->String.length
  while i.contents < n {
    if whitespace->RegExp.test(raw->String.charAt(i.contents)) {
      i := i.contents + 1
    } else {
      let start = i.contents
      if raw->String.charAt(i.contents) == "(" {
        let depth = ref(0)
        let closed = ref(false)
        while i.contents < n && !closed.contents {
          switch raw->String.charAt(i.contents) {
          | "(" => depth := depth.contents + 1
          | ")" =>
            depth := depth.contents - 1
            if depth.contents == 0 {
              closed := true
            }
          | _ => ()
          }
          i := i.contents + 1
        }
      } else {
        while (
          i.contents < n &&
          !(whitespace->RegExp.test(raw->String.charAt(i.contents))) &&
          raw->String.charAt(i.contents) != "("
        ) {
          if raw->String.charAt(i.contents) == "\"" {
            i := i.contents + 1
            while i.contents < n && raw->String.charAt(i.contents) != "\"" {
              i := i.contents + 1
            }
            if i.contents < n {
              i := i.contents + 1
            }
          } else {
            i := i.contents + 1
          }
        }
      }
      if i.contents > start {
        tokens->Array.push(raw->String.slice(~start, ~end=i.contents))->ignore
      }
    }
  }
  tokens
}

type fromMe = {q: string, fromMe: bool}

let extractFromMe = query => {
  let tokens = tokenizeQuery(query)
  let kept = tokens->Array.filter(token => token != "from:me")
  {q: kept->Array.join(" "), fromMe: kept->Array.length != tokens->Array.length}
}

let appendFromMe = (query, fromMe) =>
  if !fromMe || tokenizeQuery(query)->Array.includes("from:me") {
    query
  } else if query == "" {
    "from:me"
  } else {
    query ++ " from:me"
  }

// The extracted object is intentionally open: q is inserted first, then each
// recognized operator at its first occurrence, and tags at the end.
type extracted = dict<unknown>
type embeddedKey = [#author | #mentions | #domain | #url | #lang | #since | #until]
@get external q: extracted => string = "q"
@get_index external readEmbedded: (extracted, embeddedKey) => Nullable.t<string> = ""
@get_index external requiredEmbedded: (extracted, embeddedKey) => string = ""
@get external tag: extracted => Nullable.t<array<string>> = "tag"

let setFirst = (result, key, value) =>
  switch readEmbedded(result, key) {
  | Nullable.Value(_) => ()
  | _ => result->Dict.set(key :> string, V.toUnknown(value))
  }

let extractSearchPostsParams = query => {
  let result = dict{"q": V.toUnknown("")}
  let remaining = []
  let tags = []
  tokenizeQuery(query)->Array.forEach(token => {
    if token->String.startsWith("#") && token->String.length > 1 && !(token->String.includes(":")) {
      tags->Array.push(token->String.slice(~start=1))->ignore
    } else {
      let colonIdx = token->String.indexOf(":")
      if colonIdx == -1 {
        remaining->Array.push(token)->ignore
      } else {
        let op = token->String.slice(~start=0, ~end=colonIdx)
        let value = token->String.slice(~start=colonIdx + 1)
        if value == "" {
          remaining->Array.push(token)->ignore
        } else {
          switch op {
          | "from" =>
            if value == "me" {
              remaining->Array.push(token)->ignore
            } else {
              setFirst(result, #author, stripHandleMarker(value))
            }
          | "mentions" | "to" =>
            if value == "me" {
              remaining->Array.push(token)->ignore
            } else {
              setFirst(result, #mentions, stripHandleMarker(value))
            }
          | "domain" => setFirst(result, #domain, value)
          | "url" => setFirst(result, #url, value)
          | "lang" => setFirst(result, #lang, value)
          | "since" =>
            if dateRegex->RegExp.test(value) {
              setFirst(result, #since, value)
            } else {
              remaining->Array.push(token)->ignore
            }
          | "until" =>
            if dateRegex->RegExp.test(value) {
              setFirst(result, #until, value)
            } else {
              remaining->Array.push(token)->ignore
            }
          | _ => remaining->Array.push(token)->ignore
          }
        }
      }
    }
  })
  if tags->Array.length > 0 {
    result->Dict.set("tag", V.toUnknown(tags))
  }
  result->Dict.set("q", V.toUnknown(remaining->Array.join(" ")))
  result
}

let arrayOrEmpty = value =>
  switch value {
  | Nullable.Value(values) => values
  | _ => []
  }

let singleton = (embedded, key) =>
  if V.isTruthy(readEmbedded(embedded, key)) {
    Nullable.make([requiredEmbedded(embedded, key)])
  } else {
    Nullable.undefined
  }

let mergeList = (a, b) => {
  let merged = Array.concat(arrayOrEmpty(a), arrayOrEmpty(b))->Set.fromArray->Set.toArray
  merged->Array.length > 0 ? Some(merged) : None
}

let prefer = (primary, fallback) =>
  switch primary {
  | Nullable.Value(_) => primary
  | _ => fallback()
  }

let parseTimestamp = value =>
  switch value {
  | Nullable.Value(value) if V.isTruthy(value) =>
    let date = Date.fromString(value)
    Float.isNaN(date->Date.getTime)
      ? None
      : Some(date->Date.toISOString->String.split(".")->Array.getUnsafe(0) ++ "Z")
  | _ => None
  }

type v2Params = dict<unknown>

let setMerged = (params, key: Search.listParamKey, a, b) =>
  switch mergeList(a, b) {
  | Some(values) => params->Dict.set(key :> string, V.toUnknown(values))
  | _ => ()
  }

let setApiList = (params, apiFilters, key: Search.listParamKey) =>
  switch Search.readApiList(apiFilters, key) {
  | Nullable.Value(values) if V.isTruthy(values) =>
    params->Dict.set(key :> string, V.toUnknown(Search.readApiList(apiFilters, key)))
  | _ => ()
  }

let setApiFlag = (params, apiFilters, key: Search.flagParamKey) =>
  if V.isTruthy(Search.readApiFlag(apiFilters, key)) {
    params->Dict.set(key :> string, V.toUnknown(true))
  }

let buildSearchPostsV2Filters = (embedded, filters) => {
  let apiFilters = switch filters {
  | Nullable.Value(filters) if V.isTruthy(filters) => Search.filtersToApiParams(filters)
  | _ => Dict.make()
  }
  let params = Dict.make()
  setMerged(
    params,
    #authors,
    singleton(embedded, #author),
    Search.readApiList(apiFilters, #authors),
  )
  setMerged(
    params,
    #mentions,
    singleton(embedded, #mentions),
    Search.readApiList(apiFilters, #mentions),
  )
  setMerged(
    params,
    #domains,
    singleton(embedded, #domain),
    Search.readApiList(apiFilters, #domains),
  )
  setMerged(params, #urls, singleton(embedded, #url), Search.readApiList(apiFilters, #urls))
  setMerged(params, #hashtags, tag(embedded), Search.readApiList(apiFilters, #hashtags))
  let language = prefer(Search.readApiScalar(apiFilters, #language), () =>
    readEmbedded(embedded, #lang)
  )
  switch language {
  | Nullable.Value(language) if V.isTruthy(language) =>
    params->Dict.set("languages", V.toUnknown([language]))
  | _ => ()
  }
  switch parseTimestamp(
    prefer(Search.readApiScalar(apiFilters, #since), () => readEmbedded(embedded, #since)),
  ) {
  | Some(since) => params->Dict.set("since", V.toUnknown(since))
  | None => ()
  }
  switch parseTimestamp(
    prefer(Search.readApiScalar(apiFilters, #until), () => readEmbedded(embedded, #until)),
  ) {
  | Some(until) => params->Dict.set("until", V.toUnknown(until))
  | None => ()
  }
  [
    #excludeAuthors,
    #excludeMentions,
    #excludeDomains,
    #excludeUrls,
    #excludeHashtags,
  ]->Array.forEach(key => setApiList(params, apiFilters, key))
  [#hasMedia, #hasVideo, #following, #excludeReplies, #repliesOnly]->Array.forEach(key =>
    setApiFlag(params, apiFilters, key)
  )
  params
}
