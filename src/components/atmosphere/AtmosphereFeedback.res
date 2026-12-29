type feedback = (string, option<FeedFeedback.unspeccedPayload>) => unit
// Invoke the existing optional-payload callback with one argument, not an explicit undefined payload.
@send external sendEvent: (feedback, option<unit>, string) => unit = "call"
let context = React.createContext((None: option<feedback>))
ReactState.setContextDisplayName(context, "AtmosphereFeedbackContext")

module Provider = {
  let make = React.Context.provider(context)
}

let \"AtmosphereFeedbackProvider" = Provider.make
let useAtmosphereFeedback = () => React.useContext(context)

// Multiple record URIs may hydrate to one external URL. Only log feedback
// when exactly one valid, unqualified record of the expected collection exists.
let getAtmosphereFeedbackUri = content => {
  let collection =
    AtmosphereRecordIdentity.kind(content)->AtmosphereRecordIdentity.collectionForKind
  let view = AtmosphereRecordIdentity.view(content)
  let records = Set.make()
  for reference of view.associatedRefs->Nullable.toOption->Option.getOr([])->Array.asIterable {
    switch RescriptAtproto.AtUri.parse(reference.uri) {
    | Some({uri, parts})
      if parts.collection === Some(collection) &&
      JsValue.isTruthy(parts.rkey) &&
      !JsValue.isTruthy(parts.query) &&
      !JsValue.isTruthy(parts.hash) =>
      Set.add(records, uri)->ignore
    | _ => ()
    }
  }
  if Set.size(records) === 1 {
    switch Set.values(records)->IteratorObject.next {
    | Iterator.Yield({value}) => Some(value)
    | Return(_) => None
    }
  } else {
    None
  }
}
