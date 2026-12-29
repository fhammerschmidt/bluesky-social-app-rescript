module Client = RescriptAtproto.Client

type input = {uri: string, cid: string}
type unlikeInput = {uri: string}
type result = {uri: string}

let useLikeMutation = () => {
  let pdsClient = SessionContexts.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({uri, cid}: input) => {
      let response = await pdsClient->Client.call(PostActions.like, {uri, cid})
      ({uri: RescriptAtproto.AtUri.uriStringToString(response.uri)}: result)
    },
  })
}

let useUnlikeMutation = () => {
  let pdsClient = SessionContexts.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({uri}: unlikeInput) => {
      let _ = await pdsClient->Client.call(PostActions.deleteLike, uri)
    },
  })
}
