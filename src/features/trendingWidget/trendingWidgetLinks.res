/*
 * Widget links carry analytics params that are stripped before routing.
 * The widget layouts cannot import this file and write the Explore URL by hand.
 */
let refSrc = "widget"
let src = "ref_src"
let rankParam = "ref_rank"
let recIdParam = "ref_rec_id"
let sizeParam = "ref_size"

type topicInput = {rank: float, recId: Nullable.t<string>}
type topicClick = {path: string, rank: float, recId: option<string>}
type exploreClick = {size: option<string>}

@val external number: Null.t<string> => float = "Number"
@val @scope("Number") external isInteger: float => bool = "isInteger"

let optionOfNull = (value: Null.t<string>) =>
  switch value {
  | Null.Value(value) => Some(value)
  | Null.Null => None
  }

let createWidgetTopicUrl = (link, input: topicInput) => {
  let rank = input.rank
  let recId = input.recId
  let url = UrlBindings.makeWithBase(link, "https://bsky.app")
  let params = url->UrlBindings.searchParams
  params->UrlBindings.set(src, refSrc)
  params->UrlBindings.set(rankParam, String.make(rank))
  switch recId {
  | Value(recId) if recId != "" => params->UrlBindings.set(recIdParam, recId)
  | _ => ()
  }
  url->UrlBindings.urlToString
}

let parseWidgetTopicClick = url => {
  let params = url->UrlBindings.searchParams
  if params->UrlBindings.get(src) != Null.make(refSrc) {
    None
  } else {
    let rank = params->UrlBindings.get(rankParam)->number
    if !isInteger(rank) || rank < 1. {
      None
    } else {
      Some({
        path: url->UrlBindings.pathname,
        rank,
        recId: params->UrlBindings.get(recIdParam)->optionOfNull,
      })
    }
  }
}

let parseWidgetExploreClick = url => {
  let params = url->UrlBindings.searchParams
  if params->UrlBindings.get(src) != Null.make(refSrc) || params->UrlBindings.has(rankParam) {
    None
  } else {
    Some({size: params->UrlBindings.get(sizeParam)->optionOfNull})
  }
}

let stripWidgetTopicParams = path => {
  let queryStart = path->String.indexOf("?")
  if queryStart == -1 {
    path
  } else {
    let params = path->String.slice(~start=queryStart + 1)->UrlBindings.params
    if params->UrlBindings.get(src) != Null.make(refSrc) {
      path
    } else {
      [src, rankParam, recIdParam, sizeParam]->Array.forEach(param =>
        params->UrlBindings.delete(param)
      )
      let query = params->UrlBindings.paramsToString
      path->String.slice(~start=0, ~end=queryStart) ++ if query == "" {
          ""
        } else {
          "?" ++ query
        }
    }
  }
}
