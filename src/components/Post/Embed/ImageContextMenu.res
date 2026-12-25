module PeekMenu = Bindings.PeekMenu
module Lingui = Bindings.Lingui

type props = {
  fullsizeUri: string,
  thumbUri?: string,
  aspectRatio: option<float>,
  borderRadius?: float,
  onPreviewPress: option<unit => unit>,
  style?: Bindings.NativeStyle.t,
  children: React.element,
}

@get external styleValue: props => Bindings.NativeStyle.t = "style"
@module("#/env") external isIos: bool = "IS_IOS"

/** iOS peek-and-menu; on other platforms leave the children unchanged. */
let \"ImageContextMenu" = React.component((props: props) => {
  let fullsizeUri = props.fullsizeUri
  let thumbUri = props.thumbUri
  let aspectRatio = props.aspectRatio
  let borderRadius = props.borderRadius
  let onPreviewPress = props.onPreviewPress
  let style = styleValue(props)
  let children = props.children
  let l = Lingui.useLingui().translate
  let saveImage = SaveImage.useSaveImageToMediaLibrary()
  if !isIos {
    children
  } else {
    let handleSave = () => saveImage(fullsizeUri)->ignore
    let handleShare = () => Manip.shareImageModal({"uri": fullsizeUri})->ignore
    <PeekMenu.Root style>
      <PeekMenu.ImageTrigger
        preview={PeekMenu.Image({
          uri: fullsizeUri,
          thumbUri,
          aspectRatio: switch aspectRatio {
          | Some(ratio) if Bindings.JsValue.isTruthy(ratio) && ratio > 0. => ratio
          | _ => 1.
          },
        })}
        borderRadius
        onPreviewPress
      >
        {children}
      </PeekMenu.ImageTrigger>
      <PeekMenu.Menu>
        <PeekMenu.MenuItem id="save" onSelect=handleSave>
          <PeekMenu.MenuItemIcon icon={SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"} />
          <PeekMenu.MenuItemText>
            {React.string(l(Lingui.msg({message: "Save image"})))}
          </PeekMenu.MenuItemText>
        </PeekMenu.MenuItem>
        <PeekMenu.MenuItem id="share" onSelect=handleShare>
          <PeekMenu.MenuItemIcon
            icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
          />
          <PeekMenu.MenuItemText>
            {React.string(l(Lingui.msg({message: "Share"})))}
          </PeekMenu.MenuItemText>
        </PeekMenu.MenuItem>
      </PeekMenu.Menu>
    </PeekMenu.Root>
  }
})

let make = \"ImageContextMenu"
