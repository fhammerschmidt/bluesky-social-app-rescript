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
type exploreClick = DiscoveryMetricPayloads.trendingWidgetExploreClick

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
  let url = Url.makeWithBase(link, "https://bsky.app")
  let params = url->Url.searchParams
  params->Url.set(src, refSrc)
  params->Url.set(rankParam, String.make(rank))
  switch recId {
  | Value(recId) if recId != "" => params->Url.set(recIdParam, recId)
  | _ => ()
  }
  url->Url.toString
}

let parseWidgetTopicClick = url => {
  let params = url->Url.searchParams
  if params->Url.get(src) != Null.make(refSrc) {
    None
  } else {
    let rank = params->Url.get(rankParam)->number
    if !isInteger(rank) || rank < 1. {
      None
    } else {
      Some({
        path: url->Url.pathname,
        rank,
        recId: params->Url.get(recIdParam)->optionOfNull,
      })
    }
  }
}

let parseWidgetExploreClick = (url): option<exploreClick> => {
  let params = url->Url.searchParams
  if params->Url.get(src) != Null.make(refSrc) || params->Url.has(rankParam) {
    None
  } else {
    Some({size: params->Url.get(sizeParam)->optionOfNull})
  }
}

let stripWidgetTopicParams = path => {
  let queryStart = path->String.indexOf("?")
  if queryStart == -1 {
    path
  } else {
    let params = path->String.slice(~start=queryStart + 1)->Url.params
    if params->Url.get(src) != Null.make(refSrc) {
      path
    } else {
      [src, rankParam, recIdParam, sizeParam]->Array.forEach(param => params->Url.delete(param))
      let query = params->Url.paramsToString
      path->String.slice(~start=0, ~end=queryStart) ++ if query == "" {
          ""
        } else {
          "?" ++ query
        }
    }
  }
}
