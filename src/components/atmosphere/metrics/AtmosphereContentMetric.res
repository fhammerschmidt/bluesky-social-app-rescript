module Types = AtmosphereMetricTypes
module Identity = AtmosphereRecordIdentity

// Use the card's own record, not the recommendation that surfaced it. The
// native parser rejects malformed AT URIs without throwing.
let getContentMetricContextProps = (
  contentType: Identity.kind,
  view: Identity.refsView,
  rest: Types.itemRest,
) => {
  let collection = Identity.collectionForKind(contentType)
  let result = ref((None: option<Types.item>))
  for reference of view.associatedRefs->Nullable.toOption->Option.getOr([])->Array.asIterable {
    switch RescriptAtproto.AtUri.parse(reference.uri) {
    | Some({parts})
      if parts.collection === Some(collection) &&
        RescriptAtproto.Identifiers.isValidDid(parts.authority) =>
      result := Some(
        Types.withIdentity(rest, {uri: reference.uri, collection, authorDid: parts.authority}),
      )
      break
    | _ => ()
    }
  }
  result.contents
}

let getContentMetric = (content, rest) =>
  getContentMetricContextProps(Identity.kind(content), Identity.view(content), rest)

let recommendationSource = context =>
  context
  ->Option.flatMap(context => String.split(context, ":")->Array.get(0))
  ->Option.filter(source => source !== "")
