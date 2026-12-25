module ImageView = {
  type props = {
    lightbox: Null.t<LightboxTypes.lightbox>,
    onRequestClose: unit => unit,
    onPressSave: string => unit,
    onPressShare: string => unit,
  }

  @module("./pager/ImagePager") external make: React.component<props> = "default"
}

type props = {}

let \"Lightbox" = React.component((_props: props) => {
  let {activeLightbox} = LightboxState.useLightbox()
  let {closeLightbox} = LightboxState.useLightboxControls()
  let onClose = React.useCallback1(() => closeLightbox()->ignore, [closeLightbox])
  let saveImageToAlbum = SaveImage.useSaveImageToMediaLibrary()
  <ImageView
    lightbox=activeLightbox
    onRequestClose=onClose
    onPressSave={uri => saveImageToAlbum(uri)->ignore}
    onPressShare={uri => Manip.shareImageModal({"uri": uri})->ignore}
  />
})

let make = \"Lightbox"
