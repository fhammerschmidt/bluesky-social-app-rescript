@module("#/lib/link-meta/resolve-short-link")
external resolveShortLink: string => promise<string> = "resolveShortLink"

@module("#/state/queries/index") @scope(("STALE", "HOURS")) external oneHour: float = "ONE"
let rootUri = "https://go.bsky.app/"
let rqkeyRoot = "resolved-short-link"
let \"RQKEY" = code => [rqkeyRoot, code]
type props = {code: string}

let useResolvedStarterPackShortLink = ({code}: props) =>
  Bindings.ReactQuery.useRetryStaleQuery({
    queryKey: \"RQKEY"(code),
    queryFn: async () => {
      let uri = rootUri ++ code
      let res = await resolveShortLink(uri)
      StarterPack.parseStarterPackUri(Nullable.make(res))
    },
    retry: 1,
    enabled: Bindings.JsValue.isTruthy(code),
    staleTime: oneHour,
  })
