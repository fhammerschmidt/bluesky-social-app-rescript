@module("#/lib/link-meta/linkMetaShortLink")
external resolveShortLink: string => promise<string> = "resolveShortLink"

let rootUri = "https://go.bsky.app/"
let rqkeyRoot = "resolved-short-link"
let \"RQKEY" = code => [rqkeyRoot, code]
type props = {code: string}

let useResolvedStarterPackShortLink = ({code}: props) =>
  ReactQuery.useRetryStaleQuery({
    queryKey: \"RQKEY"(code),
    queryFn: async () => {
      let uri = rootUri ++ code
      let res = await resolveShortLink(uri)
      StarterPack.parseStarterPackUri(Nullable.make(res))
    },
    retry: 1,
    enabled: JsValue.isTruthy(code),
    staleTime: QueryTiming.oneHour,
  })
