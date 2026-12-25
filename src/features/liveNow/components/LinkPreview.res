module Style = NativeStyle
module Lingui = Bindings.Lingui

type linkMeta = {url: string, title?: string, image?: string}
type props = {linkMeta?: linkMeta, loading: bool}

let make = React.component(({?linkMeta, loading}: props) => {
  let t = RescriptUi.useTheme()
  let (imageLoadError, setImageLoadError) = ReactState.useBoolState(false)
  let linkMeta = linkMeta->Option.filter(JsValue.isTruthy)
  if linkMeta->Option.isNone && !loading {
    React.null
  } else {
    <NativeView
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
      <NativeView
        style={Style.Array([
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "minHeight": JsValue.toUnknown(64.),
              "width": JsValue.toUnknown(114.),
            },
          ),
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.gapXs,
        ])}
      >
        {switch linkMeta->Option.flatMap(meta => meta.image) {
        | Some(image) if JsValue.isTruthy(image) =>
          <ExpoImage.ErrorAware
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
        | Some(meta) if !(meta.image->Option.getOr("")->JsValue.isTruthy) || imageLoadError =>
          <>
            {React.jsx(
              SvgIconImage.\"Image_Stroke2_Corner2_Rounded",
              dict{"style": JsValue.toUnknown([t.atoms->RescriptUi.textContrastLow])},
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
      </NativeView>
      <NativeView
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
                | Some(title) if JsValue.isTruthy(title) => title
                | _ => meta.url
                },
              )}
            </RescriptUi.Text>
            <NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gap2xs])}
            >
              {React.jsx(
                SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("xs"),
                  "style": JsValue.toUnknown([t.atoms->RescriptUi.textContrastLow]),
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
            </NativeView>
          </>
        | None =>
          <>
            <LoadingPlaceholder height={Number(16.)} width={Number(128.)} style=Style.Undefined />
            <LoadingPlaceholder height={Number(12.)} width={Number(72.)} style=Style.Undefined />
          </>
        }}
      </NativeView>
    </NativeView>
  }
})

let \"LinkPreview" = make
