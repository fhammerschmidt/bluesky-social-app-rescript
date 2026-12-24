type listView = RescriptAtproto.Graph.listView
let \"RQKEY_ROOT": string
let \"RQKEY": string => array<string>
let useListQuery: option<string> => Bindings.ReactQuery.observedQueryResult<listView>

type optOutProps = {
  list: listView,
  onError: Bindings.JsPromise.reason => unit,
  onSuccess?: [#optOut | #undo] => unit,
}

type optOutVariables = {referenceListOptOut: Nullable.t<string>}
type optOutResult = {referenceListOptOut: Nullable.t<string>, didObserveRequestedState: bool}

let useReferenceListOptOutMutation: optOutProps => Bindings.ReactQuery.variableMutationResult<
  optOutVariables,
  optOutResult,
>

type imageMeta = {path: string, mime: string}

type createParams = {
  purpose: string,
  name: string,
  description: string,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

type metadataParams = {
  uri: string,
  name: string,
  description: string,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

type uriProps = {uri: string}
type muteProps = {uri: string, mute: bool}
type blockProps = {uri: string, block: bool}

let useListCreateMutation: unit => Bindings.ReactQuery.variableMutationResult<
  createParams,
  RescriptAtproto.Client.writeRef,
>

let useListMetadataMutation: unit => Bindings.ReactQuery.variableMutationResult<
  metadataParams,
  RescriptAtproto.Client.writeRef,
>

let useListDeleteMutation: unit => Bindings.ReactQuery.variableMutationResult<uriProps, unit>
let useListMuteMutation: unit => Bindings.ReactQuery.variableMutationResult<muteProps, unit>
let useListBlockMutation: unit => Bindings.ReactQuery.variableMutationResult<blockProps, unit>
