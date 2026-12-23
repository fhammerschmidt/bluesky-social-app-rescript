module Search = SearchParams
module Query = SearchPostsParams
module V = Bindings.JsValue

type repliesFilter = [#all | #none | #only]
type mediaFilter = [#all | #media | #video]
type fromFilter = [#anyone | #following | #me]
type filterField = [#authors | #mentions | #domains | #urls | #tags]
type filterMode = [#"include" | #exclude]

let \"FILTER_FIELDS": array<filterField> = [#authors, #mentions, #domains, #urls, #tags]
let \"HANDLE_FIELDS" = Set.fromArray([#authors, #mentions])

type filter = {id: string, field: filterField, mode: filterMode, value: string}
let nextFilterId = ref(0.)

let makeFilter = (field, value, mode) => {
  let id = "filter-" ++ Float.toString(nextFilterId.contents)
  nextFilterId := nextFilterId.contents +. 1.
  {id, field, mode: mode->Option.getOr(#"include"), value: value->Option.getOr("")}
}

let marker = field =>
  switch field {
  | #authors | #mentions => Some("@")
  | #tags => Some("#")
  | _ => None
  }

let dateRegex = /^\d{4}-\d{2}-\d{2}$/

let isValidDate = value =>
  dateRegex->RegExp.test(value) &&
    !Float.isNaN((value ++ "T00:00:00")->Date.fromString->Date.getTime)

type dialogState = {
  query: string,
  exactPhrase: string,
  negatedWords: string,
  language: string,
  replies: repliesFilter,
  media: mediaFilter,
  following: fromFilter,
  since: string,
  until: string,
  filters: array<filter>,
}

let whitespace = /\s+/

let fieldKey = (mode, field): Search.filterKey =>
  switch mode {
  | #"include" =>
    switch field {
    | #authors => #author
    | #mentions => #mentions
    | #domains => #domain
    | #urls => #url
    | #tags => #tag
    }
  | #exclude =>
    switch field {
    | #authors => #excludeAuthor
    | #mentions => #excludeMentions
    | #domains => #excludeDomain
    | #urls => #excludeUrl
    | #tags => #excludeTag
    }
  }

let isSimpleWord = word => word->String.length > 0 && !(word->String.includes("\""))

type freeText = {query: string, exactPhrase: string, negatedWords: string, fromMe: bool}

let parseFreeText = raw => {
  let queryParts = []
  let negatedWords = []
  let exactPhrase = ref("")
  let fromMe = ref(false)
  Query.tokenizeQuery(raw)->Array.forEach(token => {
    if token == "from:me" {
      fromMe := true
    } else if (
      token->String.startsWith("\"") && token->String.endsWith("\"") && token->String.length > 1
    ) {
      let inner = token->String.slice(~start=1, ~end=-1)
      if !(inner->String.includes("\"")) {
        exactPhrase := inner
      } else {
        queryParts->Array.push(token)->ignore
      }
    } else if (
      token->String.startsWith("-") && token->String.length > 1 && !(token->String.includes(":"))
    ) {
      let word = token->String.slice(~start=1)
      if isSimpleWord(word) {
        negatedWords->Array.push(word)->ignore
      } else {
        queryParts->Array.push(token)->ignore
      }
    } else {
      queryParts->Array.push(token)->ignore
    }
  })
  {
    query: queryParts->Array.join(" "),
    exactPhrase: exactPhrase.contents,
    negatedWords: negatedWords->Array.join(" "),
    fromMe: fromMe.contents,
  }
}

let words = text =>
  text
  ->String.splitByRegExp(whitespace)
  ->Array.filterMap(value =>
    switch value {
    | Some(value) if V.isTruthy(value) => Some(value)
    | _ => None
    }
  )

let mergeValues = (a, b) =>
  (a->Nullable.getOr("") ++ " " ++ b->Nullable.getOr(""))
  ->words
  ->Set.fromArray
  ->Set.toArray
  ->Array.join(" ")

type includeValues = {
  authors: string,
  mentions: string,
  domains: string,
  urls: string,
  tags: string,
}

let includeValue = (values: includeValues, field) =>
  switch field {
  | #authors => values.authors
  | #mentions => values.mentions
  | #domains => values.domains
  | #urls => values.urls
  | #tags => values.tags
  }

let preferred = (primary, fallback) =>
  switch primary {
  | Nullable.Value(_) => primary
  | _ => fallback()
  }

let equalsFilter = (filters, key, value) =>
  switch Search.readFilter(filters, key) {
  | Nullable.Value(raw) => raw == value
  | _ => false
  }

let validDateOrEmpty = value =>
  switch value {
  | Nullable.Value(value) if V.isTruthy(value) && isValidDate(value) => value
  | _ => ""
  }

let parseAdvancedSearch = (q, filters) => {
  let lifted = Query.extractSearchPostsParams(q)
  let freeText = parseFreeText(Query.q(lifted))
  let includeValues = {
    authors: mergeValues(Search.readFilter(filters, #author), Query.readEmbedded(lifted, #author)),
    mentions: mergeValues(
      Search.readFilter(filters, #mentions),
      Query.readEmbedded(lifted, #mentions),
    ),
    domains: mergeValues(Search.readFilter(filters, #domain), Query.readEmbedded(lifted, #domain)),
    urls: mergeValues(Search.readFilter(filters, #url), Query.readEmbedded(lifted, #url)),
    tags: mergeValues(
      Search.readFilter(filters, #tag),
      switch Query.tag(lifted) {
      | Nullable.Value(tags) => Nullable.make(tags->Array.join(" "))
      | _ => Nullable.undefined
      },
    ),
  }
  let filterRows = []
  let modes = [#"include", #exclude]
  \"FILTER_FIELDS"->Array.forEach(field =>
    modes->Array.forEach(mode => {
      let value = switch mode {
      | #"include" => Nullable.make(includeValue(includeValues, field))
      | #exclude => Search.readFilter(filters, fieldKey(mode, field))
      }
      switch value {
      | Nullable.Value(value) if V.isTruthy(value) =>
        filterRows
        ->Array.push(
          makeFilter(
            field,
            Some(\"HANDLE_FIELDS"->Set.has(field) ? value ++ " " : value),
            Some(mode),
          ),
        )
        ->ignore
      | _ => ()
      }
    })
  )
  let replies = if equalsFilter(filters, #replies, "none") {
    #none
  } else if equalsFilter(filters, #replies, "only") {
    #only
  } else {
    #all
  }
  let media = if equalsFilter(filters, #media, "true") {
    #media
  } else if equalsFilter(filters, #video, "true") {
    #video
  } else {
    #all
  }
  let lang =
    preferred(Search.readFilter(filters, #lang), () =>
      Query.readEmbedded(lifted, #lang)
    )->Nullable.getOr("")
  let since = preferred(Search.readFilter(filters, #since), () =>
    Query.readEmbedded(lifted, #since)
  )
  let until = preferred(Search.readFilter(filters, #until), () =>
    Query.readEmbedded(lifted, #until)
  )
  let following = if freeText.fromMe || equalsFilter(filters, #from, "me") {
    #me
  } else if equalsFilter(filters, #following, "true") {
    #following
  } else {
    #anyone
  }
  {
    query: freeText.query,
    exactPhrase: freeText.exactPhrase,
    negatedWords: freeText.negatedWords,
    language: lang,
    replies,
    media,
    following,
    since: validDateOrEmpty(since),
    until: validDateOrEmpty(until),
    filters: filterRows,
  }
}

type submitState = {
  query: string,
  exactPhrase: string,
  negatedWords: string,
  language: string,
  replies: repliesFilter,
  media: mediaFilter,
  following: fromFilter,
  dateSince: string,
  dateSinceActive: bool,
  dateUntil: string,
  dateUntilActive: bool,
  filters: array<filter>,
}

type submitted = {q: string, filters: Search.filters}

let serializeAdvancedSearch = (state: submitState) => {
  let parts = []
  if V.isTruthy(state.query->String.trim) {
    parts->Array.push(state.query->String.trim)->ignore
  }
  let exactPhrase = state.exactPhrase->String.trim
  if V.isTruthy(exactPhrase) {
    parts
    ->Array.push(exactPhrase->String.includes("\"") ? exactPhrase : "\"" ++ exactPhrase ++ "\"")
    ->ignore
  }
  state.negatedWords
  ->String.trim
  ->words
  ->Array.forEach(word => {
    let bare = word->String.replaceRegExp(/^-+/, "")
    parts->Array.push(isSimpleWord(bare) ? "-" ++ bare : word)->ignore
  })
  let filters = Dict.make()
  let valuesByKey = Map.make()
  state.filters->Array.forEach(filter => {
    let fieldMarker = marker(filter.field)
    let values =
      filter.value
      ->String.trim
      ->words
      ->Array.map(value =>
        switch fieldMarker {
        | Some(marker) if value->String.startsWith(marker) => value->String.slice(~start=1)
        | _ => value
        }
      )
      ->Array.filter(value => V.isTruthy(value))
    if values->Array.length > 0 {
      let key = fieldKey(filter.mode, filter.field)
      let set = switch valuesByKey->Map.get(key) {
      | Some(set) => set
      | None => Set.make()
      }
      values->Array.forEach(value => set->Set.add(value))
      valuesByKey->Map.set(key, set)
    }
  })
  valuesByKey->Map.forEachWithKey((set, key) =>
    filters->Dict.set(key :> string, set->Set.toArray->Array.join(" "))
  )
  if V.isTruthy(state.language) {
    filters->Dict.set("lang", state.language)
  }
  if state.dateSinceActive && V.isTruthy(state.dateSince) {
    filters->Dict.set("since", state.dateSince)
  }
  if state.dateUntilActive && V.isTruthy(state.dateUntil) {
    filters->Dict.set("until", state.dateUntil)
  }
  if state.replies == #none {
    filters->Dict.set("replies", "none")
  }
  if state.replies == #only {
    filters->Dict.set("replies", "only")
  }
  if state.media == #media {
    filters->Dict.set("media", "true")
  } else if state.media == #video {
    filters->Dict.set("video", "true")
  }
  let {q, fromMe} = Query.extractFromMe(parts->Array.join(" "))
  if state.following == #following {
    filters->Dict.set("following", "true")
  } else if state.following == #me || fromMe {
    filters->Dict.set("from", "me")
  }
  {q, filters}
}
