module U = VideoComposerUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module A = MessageItemUi

type props = U.backdropProps
type thumbnail = {uri: string}
type queryKey = {queryKey: array<string>}
type signal = {aborted: bool}
type context = {signal: signal}
type queryOptions = {queryKey: array<string>, queryFn: context => promise<thumbnail>}
type query = {data: Nullable.t<thumbnail>}
type file
@module("expo-file-system") @new external makeFile: string => file = "File"
@send external deleteFile: file => unit = "delete"

@module("expo-video-thumbnails")
external getThumbnailAsync: string => promise<thumbnail> = "getThumbnailAsync"

@send
external getQueriesData: (U.queryClient, queryKey) => array<(unknown, Nullable.t<thumbnail>)> =
  "getQueriesData"

@send external removeQueries: (U.queryClient, queryKey) => unit = "removeQueries"
@module("@tanstack/react-query") external useQuery: queryOptions => query = "useQuery"
let \"RQKEY" = "video-thumbnail"

let deleteThumbnail = thumbnail =>
  try makeFile(thumbnail.uri)->deleteFile catch {
  | _ => ()
  }

let clearThumbnailCache = queryClient => {
  queryClient
  ->getQueriesData({queryKey: [\"RQKEY"]})
  ->Array.forEach(((_, thumbnail)) =>
    switch thumbnail {
    | Nullable.Value(thumbnail) if V.isTruthy(thumbnail) => deleteThumbnail(thumbnail)
    | _ => ()
    }
  )
  queryClient->removeQueries({queryKey: [\"RQKEY"]})
}

module Image = {
  type props = {
    style: Style.t,
    source: string,
    cachePolicy: [#none],
    accessibilityIgnoresInvertColors: bool,
    blurRadius: float,
    contentFit: [#cover],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

let \"VideoTranscodeBackdrop" = ({uri}: props) => {
  let {data: thumbnail} = useQuery({
    queryKey: [\"RQKEY", uri],
    queryFn: async ({signal}) => {
      let result = await getThumbnailAsync(uri)
      if signal.aborted {
        deleteThumbnail(result)
        JsError.throwWithMessage("Thumbnail generation canceled")
      }
      result
    },
  })
  switch thumbnail {
  | Nullable.Value(thumbnail) if V.isTruthy(thumbnail) =>
    <A.AnimatedView style={Ui.flex1} entering={Bindings.Reanimated.fadeIn}>
      <Image
        style={Ui.flex1}
        source={thumbnail.uri}
        cachePolicy=#none
        accessibilityIgnoresInvertColors=true
        blurRadius=15.
        contentFit=#cover
      />
    </A.AnimatedView>
  | _ => React.null
  }
}

let \"VideoTranscodeBackdrop" = React.component(\"VideoTranscodeBackdrop")
