type errorClass
let \"PostChangedError": errorClass
let \"EditNotConfirmedError": errorClass

type input = {
  post: RescriptAtproto.PostView.t,
  richtext: Nullable.t<SdkRichText.t>,
  langs: array<string>,
  alts: array<string>,
  labels: array<EditPostUtil.selfLabel>,
}

type result = {cid: RescriptAtproto.Identifiers.cidString, record: EditPostUtil.postRecord}
let useEditPostMutation: unit => ReactQuery.variableMutationResult<input, result>
