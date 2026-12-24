module Style = Bindings.NativeStyle

let linkFaviconUrl = (link: ProfileLinkTypes.profileLink, did) =>
  switch link.iconUrl {
  | Some(uri) if Bindings.JsValue.isTruthy(uri) => Some(uri)
  | _ =>
    switch (link.icon, did) {
    | (Some(icon), Some(did))
      if Bindings.JsValue.isTruthy(icon) && Bindings.JsValue.isTruthy(did) =>
      Some(
        `https://cdn.bsky.app/img/avatar_thumbnail/plain/${did}/${icon->RescriptAtproto.BlobRef.cidString}@png`,
      )
    | _ => None
    }
  }

type props = {uri: string, size: float, fallback: React.element, style?: Style.t}

let make = React.component(({uri, size, fallback, ?style}: props) => {
  let (failed, setFailed) = Bindings.ReactState.useBoolState(false)
  if failed {
    fallback
  } else {
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <Bindings.ExpoImage.Favicon
        source={{uri: uri}}
        style={Style.Object(
          dict{
            "width": Bindings.JsValue.toUnknown(size),
            "height": Bindings.JsValue.toUnknown(size),
            "borderRadius": Bindings.JsValue.toUnknown(size /. 6.),
          },
        )}
        accessibilityIgnoresInvertColors=true
        onError={() => setFailed(true)}
      />
    </Bindings.NativeView>
  }
})

let \"LinkFavicon" = make

type buttonProps = {uri: string}

let \"ButtonFavicon" = React.component(({uri}: buttonProps) =>
  React.jsx(
    make,
    {
      uri,
      size: 16.,
      fallback: <LanguagePickerUi.ButtonIcon icon=SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded" />,
      style: Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(17.),
          "height": Bindings.JsValue.toUnknown(17.),
          "marginHorizontal": Bindings.JsValue.toUnknown(-2.),
        },
      ),
    },
  )
)
