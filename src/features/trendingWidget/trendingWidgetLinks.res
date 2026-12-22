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
  let url = Bindings.Url.makeWithBase(link, "https://bsky.app")
  let params = url->Bindings.Url.searchParams
  params->Bindings.Url.set(src, refSrc)
  params->Bindings.Url.set(rankParam, String.make(rank))
  switch recId {
  | Value(recId) if recId != "" => params->Bindings.Url.set(recIdParam, recId)
  | _ => ()
  }
  url->Bindings.Url.toString
}

let parseWidgetTopicClick = url => {
  let params = url->Bindings.Url.searchParams
  if params->Bindings.Url.get(src) != Null.make(refSrc) {
    None
  } else {
    let rank = params->Bindings.Url.get(rankParam)->number
    if !isInteger(rank) || rank < 1. {
      None
    } else {
      Some({
        path: url->Bindings.Url.pathname,
        rank,
        recId: params->Bindings.Url.get(recIdParam)->optionOfNull,
      })
    }
  }
}

let parseWidgetExploreClick = url => {
  let params = url->Bindings.Url.searchParams
  if params->Bindings.Url.get(src) != Null.make(refSrc) || params->Bindings.Url.has(rankParam) {
    None
  } else {
    Some({size: params->Bindings.Url.get(sizeParam)->optionOfNull})
  }
}

let stripWidgetTopicParams = path => {
  let queryStart = path->String.indexOf("?")
  if queryStart == -1 {
    path
  } else {
    let params = path->String.slice(~start=queryStart + 1)->Bindings.Url.params
    if params->Bindings.Url.get(src) != Null.make(refSrc) {
      path
    } else {
      [src, rankParam, recIdParam, sizeParam]->Array.forEach(param =>
        params->Bindings.Url.delete(param)
      )
      let query = params->Bindings.Url.paramsToString
      path->String.slice(~start=0, ~end=queryStart) ++ if query == "" {
          ""
        } else {
          "?" ++ query
        }
    }
  }
}
