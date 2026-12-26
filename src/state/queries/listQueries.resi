type listView = RescriptAtproto.Graph.listView
let \"RQKEY_ROOT": string
let \"RQKEY": string => array<string>
let useListQuery: option<string> => ReactQuery.observedQueryResult<listView>

type optOutProps = {
  list: listView,
  onError: JsPromise.reason => unit,
  onSuccess?: [#optOut | #undo] => unit,
}

type optOutVariables = {referenceListOptOut: Nullable.t<string>}
type optOutResult = {referenceListOptOut: Nullable.t<string>, didObserveRequestedState: bool}

let useReferenceListOptOutMutation: optOutProps => ReactQuery.variableMutationResult<
  optOutVariables,
  optOutResult,
>

type imageMeta = {path: string, mime: string}

type createParams = {
  purpose: string,
  name: string,
  description: string,
  descriptionFacets: option<array<SdkRichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

type metadataParams = {
  uri: string,
  name: string,
  description: string,
  descriptionFacets: option<array<SdkRichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

type uriProps = {uri: string}
type muteProps = {uri: string, mute: bool}
type blockProps = {uri: string, block: bool}

let useListCreateMutation: unit => ReactQuery.variableMutationResult<
  createParams,
  RescriptAtproto.Client.writeRef,
>

let useListMetadataMutation: unit => ReactQuery.variableMutationResult<
  metadataParams,
  RescriptAtproto.Client.writeRef,
>

let useListDeleteMutation: unit => ReactQuery.variableMutationResult<uriProps, unit>
let useListMuteMutation: unit => ReactQuery.variableMutationResult<muteProps, unit>
let useListBlockMutation: unit => ReactQuery.variableMutationResult<blockProps, unit>
