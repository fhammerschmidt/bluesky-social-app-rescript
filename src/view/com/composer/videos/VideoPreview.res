module U = VideoComposerUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle

type props = U.previewProps
type videoView

module Video = {
  type props = {
    url: string,
    autoplay: bool,
    beginMuted: bool,
    forceTakeover: bool,
    ref: React.ref<Null.t<videoView>>,
  }

  @module("@bsky.app/video") external make: React.component<props> = "BlueskyVideoView"
}

module Image = {
  type source = {uri: string}

  type props = {
    style: Style.t,
    autoplay: bool,
    source: source,
    accessibilityIgnoresInvertColors: bool,
    cachePolicy: [#none],
    contentFit: [#contain],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

let \"VideoPreview" = ({asset, video, clear, isActivePost}: props) => {
  let playerRef = React.useRef(Null.null)
  let autoplayDisabled = U.useAutoplayDisabled()
  <View style={Style.Array([U.ptXs])}>
    <U.ConstrainedImage aspectRatio={U.aspectRatio(asset)} minMobileAspectRatio={14. /. 9.}>
      <View style={U.previewContainer}>
        <View style={Style.Array([U.absolute, U.inset0])}>
          {React.jsx(
            VideoTranscodeBackdrop.\"VideoTranscodeBackdrop",
            {uri: asset->Bindings.ExpoImagePicker.uri},
          )}
        </View>
        {isActivePost
          ? <>
              {video.mimeType == "image/gif"
                ? <Image
                    style={Style.Array([Ui.flex1])}
                    autoplay={!autoplayDisabled}
                    source={{uri: video.uri}}
                    accessibilityIgnoresInvertColors=true
                    cachePolicy=#none
                    contentFit=#contain
                  />
                : <Video
                    url={video.uri}
                    autoplay={!autoplayDisabled}
                    beginMuted=true
                    forceTakeover=true
                    ref=playerRef
                  />}
            </>
          : React.null}
        <U.RemoveBtn onRemove=clear />
        {autoplayDisabled ? U.playOverlay() : React.null}
      </View>
    </U.ConstrainedImage>
  </View>
}

let \"VideoPreview" = React.component(\"VideoPreview")
