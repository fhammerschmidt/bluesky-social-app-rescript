module Style = NativeStyle

module LazyViewShot = {
  let make = ReactElements.lazyModule(() => ViewShot.loadCaptureModule())
}

module Logo = {
  type props = {allowVariants: bool, width: float, fill: string}
  @module("#/view/icons/Logo") external make: React.component<props> = "Logo"
}

let cardWidth = 278.
let cardGradientPadding = 12.
let qrArea = cardWidth -. cardGradientPadding *. 2.
let qrPieceSize = 7.
let qrInnerPadding = 4.
let avatarWrapper = 72.
let avatarImage = 60.
let avatarBorder = 2.

// Vertical positions of the corner eye centers in the 33-module QR.
let eyeTopT = 3. /. 33.
let eyeBottomT = 29. /. 33.

// Keep eyes solid-colored: react-native-qrcode-styled 0.3.3 uses different
// IDs for eye gradient definitions and their Path fills.
let eyeColor = (from, to, t) => {
  let fromRgb = ColorGeneration.hexToRgbOption(from)
  let toRgb = ColorGeneration.hexToRgbOption(to)
  switch (fromRgb, toRgb) {
  | (Some(fromRgb), Some(toRgb)) =>
    ColorGeneration.rgbToHex(
      fromRgb.r +. (toRgb.r -. fromRgb.r) *. t,
      fromRgb.g +. (toRgb.g -. fromRgb.g) *. t,
      fromRgb.b +. (toRgb.b -. fromRgb.b) *. t,
    )
  | _ => from
  }
}

type props = {
  variant: Themes.variant,
  shareUrl: string,
  handle: string,
  avatarUri?: string,
  captureRef: ReactRef.t<ViewShot.instance>,
}

let \"ThemedQrCard" = React.component((
  {variant, shareUrl, handle, ?avatarUri, captureRef}: props,
) => {
  let t = RescriptUi.useTheme()
  let avatarUri = avatarUri->Option.filter(JsValue.isTruthy)
  <LazyViewShot ref=captureRef>
    <NativeView
      style={Style.Object(
        dict{
          "width": JsValue.toUnknown(cardWidth),
          "borderRadius": JsValue.toUnknown(20.),
          "backgroundColor": JsValue.toUnknown(variant.gradientFrom),
          "shadowColor": JsValue.toUnknown(variant.shadowColor),
          "shadowOpacity": JsValue.toUnknown(0.5),
          "shadowRadius": JsValue.toUnknown(25.),
          "shadowOffset": JsValue.toUnknown({"width": 4., "height": 4.}),
        },
      )}
    >
      <ExpoLinearGradient
        colors={[variant.gradientFrom, variant.gradientTo]}
        start={{x: 0.5, y: 0.}}
        end={{x: 0.5, y: 1.}}
        style={Style.Array([
          RescriptUi.alignCenter,
          Style.Object(
            dict{
              "padding": JsValue.toUnknown(cardGradientPadding),
              "borderRadius": JsValue.toUnknown(20.),
              "overflow": JsValue.toUnknown("hidden"),
            },
          ),
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(qrArea),
                "height": JsValue.toUnknown(qrArea),
                "backgroundColor": JsValue.toUnknown(RescriptUi.white(t.palette)),
                "borderRadius": JsValue.toUnknown(10.),
                "overflow": JsValue.toUnknown("hidden"),
              },
            ),
          ])}
        >
          <StyledQrCode
            data=shareUrl
            style={Style.Object(
              dict{
                "width": JsValue.toUnknown(qrArea),
                "height": JsValue.toUnknown(qrArea),
                "backgroundColor": JsValue.toUnknown(RescriptUi.white(t.palette)),
              },
            )}
            pieceSize=qrPieceSize
            padding=qrInnerPadding
            pieceBorderRadius={3.5}
            gradient={{
              kind: #linear,
              options: {
                colors: [variant.gradientFrom, variant.gradientTo],
                start: (0.5, 0.),
                end: (0.5, 1.),
              },
            }}
            outerEyesOptions={{
              topLeft: {
                borderRadius: 16.,
                color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeTopT),
              },
              topRight: {
                borderRadius: 16.,
                color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeTopT),
              },
              bottomLeft: {
                borderRadius: 16.,
                color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeBottomT),
              },
            }}
            innerEyesOptions={{
              topLeft: {color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeTopT)},
              topRight: {color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeTopT)},
              bottomLeft: {color: eyeColor(variant.gradientFrom, variant.gradientTo, eyeBottomT)},
            }}
            logo={{
              hidePieces: true,
              padding: 2.,
              scale: 0.95,
              href: switch avatarUri {
              | Some(uri) => Uri({uri: uri})
              | None => Asset(StyledQrCode.requireAsset("../../../../assets/logo.png"))
              },
            }}
          />
          <NativeView
            style={Style.Object(
              dict{
                "position": JsValue.toUnknown("absolute"),
                "width": JsValue.toUnknown(avatarWrapper),
                "height": JsValue.toUnknown(avatarWrapper),
                "borderRadius": JsValue.toUnknown(avatarWrapper /. 2.),
                "backgroundColor": JsValue.toUnknown(RescriptUi.white(t.palette)),
                "overflow": JsValue.toUnknown("hidden"),
                "alignItems": JsValue.toUnknown("center"),
                "justifyContent": JsValue.toUnknown("center"),
              },
            )}
          >
            <NativeView
              style={Style.Object(
                dict{
                  "width": JsValue.toUnknown(avatarImage),
                  "height": JsValue.toUnknown(avatarImage),
                  "borderRadius": JsValue.toUnknown(avatarImage /. 2.),
                  "borderWidth": JsValue.toUnknown(avatarBorder),
                  "borderColor": JsValue.toUnknown(RescriptUi.white(t.palette)),
                  "overflow": JsValue.toUnknown("hidden"),
                },
              )}
            >
              {switch avatarUri {
              | Some(uri) =>
                <ExpoImage.Uri
                  source={{uri: uri}}
                  style={Style.Object(
                    dict{
                      "width": JsValue.toUnknown(avatarImage -. avatarBorder *. 2.),
                      "height": JsValue.toUnknown(avatarImage -. avatarBorder *. 2.),
                      "borderRadius": JsValue.toUnknown((avatarImage -. avatarBorder *. 2.) /. 2.),
                    },
                  )}
                  accessibilityIgnoresInvertColors=true
                />
              | None =>
                <NativeView
                  style={Style.Array([
                    RescriptUi.flex1,
                    RescriptUi.alignCenter,
                    RescriptUi.justifyCenter,
                  ])}
                >
                  <Logo allowVariants=false width={40.} fill=variant.qrPrimary />
                </NativeView>
              }}
            </NativeView>
          </NativeView>
        </NativeView>
        <RescriptUi.EllipsizedText
          style={Style.Array([
            RescriptUi.fontMedium,
            RescriptUi.textMd,
            Style.Object(
              dict{
                "color": JsValue.toUnknown(variant.handleColor),
                "paddingTop": JsValue.toUnknown(12.),
                "paddingBottom": JsValue.toUnknown(2.),
              },
            ),
          ])}
          numberOfLines={1.}
          ellipsizeMode=#middle
        >
          {React.string(`@${handle}`)}
        </RescriptUi.EllipsizedText>
      </ExpoLinearGradient>
    </NativeView>
  </LazyViewShot>
})

let make = \"ThemedQrCard"
