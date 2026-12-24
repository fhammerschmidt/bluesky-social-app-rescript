module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type linkMeta = {url: string, title?: string, image?: string}
type props = {linkMeta?: linkMeta, loading: bool}

let make = React.component(({?linkMeta, loading}: props) => {
  let t = RescriptUi.useTheme()
  let (imageLoadError, setImageLoadError) = Bindings.ReactState.useBoolState(false)
  let linkMeta = linkMeta->Option.filter(Bindings.JsValue.isTruthy)
  if linkMeta->Option.isNone && !loading {
    React.null
  } else {
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.border,
        Style.Object(t.atoms.border_contrast_low),
        Style.Object(t.atoms.bg),
        RescriptUi.flexRow,
        RescriptUi.roundedSm,
        RescriptUi.overflowHidden,
        RescriptUi.alignStretch,
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "minHeight": Bindings.JsValue.toUnknown(64.),
              "width": Bindings.JsValue.toUnknown(114.),
            },
          ),
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.gapXs,
        ])}
      >
        {switch linkMeta->Option.flatMap(meta => meta.image) {
        | Some(image) if Bindings.JsValue.isTruthy(image) =>
          <Bindings.ExpoImage.ErrorAware
            source=image
            accessibilityIgnoresInvertColors=true
            transition=200.
            style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
            contentFit=#cover
            onLoad={() => setImageLoadError(false)}
            onError={() => setImageLoadError(true)}
            useAppleWebpCodec=true
          />
        | _ => React.null
        }}
        {switch linkMeta {
        | Some(meta)
          if !(meta.image->Option.getOr("")->Bindings.JsValue.isTruthy) || imageLoadError =>
          <>
            {React.jsx(
              SvgIconImage.\"Image_Stroke2_Corner2_Rounded",
              dict{"style": Bindings.JsValue.toUnknown([t.atoms->RescriptUi.textContrastLow])},
            )}
            <RescriptUi.Text
              style={Style.Array([
                Style.Object(t.atoms->RescriptUi.textContrastLow),
                RescriptUi.textXs,
                RescriptUi.textCenter,
              ])}
            >
              {Lingui.trans(Lingui.msgTag`No image`)}
            </RescriptUi.Text>
          </>
        | _ => React.null
        }}
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.justifyCenter,
          RescriptUi.pySm,
          RescriptUi.gapXs,
          RescriptUi.pxMd,
        ])}
      >
        {switch linkMeta {
        | Some(meta) =>
          <>
            <RescriptUi.Text
              numberOfLines=2.
              style={Style.Array([
                RescriptUi.leadingSnug,
                RescriptUi.fontSemiBold,
                RescriptUi.textMd,
              ])}
            >
              {React.string(
                switch meta.title {
                | Some(title) if Bindings.JsValue.isTruthy(title) => title
                | _ => meta.url
                },
              )}
            </RescriptUi.Text>
            <Bindings.NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gap2xs])}
            >
              {React.jsx(
                SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
                dict{
                  "size": Bindings.JsValue.toUnknown("xs"),
                  "style": Bindings.JsValue.toUnknown([t.atoms->RescriptUi.textContrastLow]),
                },
              )}
              <RescriptUi.Text
                numberOfLines=1.
                style={Style.Array([
                  RescriptUi.textXs,
                  RescriptUi.leadingSnug,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
              >
                {React.string(UrlHelpers.toNiceDomain(meta.url))}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </>
        | None =>
          <>
            <LoadingPlaceholder height={Number(16.)} width={Number(128.)} style=Style.Undefined />
            <LoadingPlaceholder height={Number(12.)} width={Number(72.)} style=Style.Undefined />
          </>
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
  }
})

let \"LinkPreview" = make
