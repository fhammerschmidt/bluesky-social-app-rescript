module Style = Bindings.NativeStyle

module LazyViewShot = {
  let make = Bindings.ReactElements.lazyModule(() => Bindings.ViewShot.loadCaptureModule())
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
  captureRef: Bindings.ReactRef.t<Bindings.ViewShot.instance>,
}

let \"ThemedQrCard" = React.component((
  {variant, shareUrl, handle, ?avatarUri, captureRef}: props,
) => {
  let t = RescriptUi.useTheme()
  let avatarUri = avatarUri->Option.filter(Bindings.JsValue.isTruthy)
  <LazyViewShot ref=captureRef>
    <Bindings.NativeView
      style={Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(cardWidth),
          "borderRadius": Bindings.JsValue.toUnknown(20.),
          "backgroundColor": Bindings.JsValue.toUnknown(variant.gradientFrom),
          "shadowColor": Bindings.JsValue.toUnknown(variant.shadowColor),
          "shadowOpacity": Bindings.JsValue.toUnknown(0.5),
          "shadowRadius": Bindings.JsValue.toUnknown(25.),
          "shadowOffset": Bindings.JsValue.toUnknown({"width": 4., "height": 4.}),
        },
      )}
    >
      <Bindings.ExpoLinearGradient
        colors={[variant.gradientFrom, variant.gradientTo]}
        start={{x: 0.5, y: 0.}}
        end={{x: 0.5, y: 1.}}
        style={Style.Array([
          RescriptUi.alignCenter,
          Style.Object(
            dict{
              "padding": Bindings.JsValue.toUnknown(cardGradientPadding),
              "borderRadius": Bindings.JsValue.toUnknown(20.),
              "overflow": Bindings.JsValue.toUnknown("hidden"),
            },
          ),
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(qrArea),
                "height": Bindings.JsValue.toUnknown(qrArea),
                "backgroundColor": Bindings.JsValue.toUnknown(RescriptUi.white(t.palette)),
                "borderRadius": Bindings.JsValue.toUnknown(10.),
                "overflow": Bindings.JsValue.toUnknown("hidden"),
              },
            ),
          ])}
        >
          <Bindings.StyledQrCode
            data=shareUrl
            style={Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(qrArea),
                "height": Bindings.JsValue.toUnknown(qrArea),
                "backgroundColor": Bindings.JsValue.toUnknown(RescriptUi.white(t.palette)),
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
              | None => Asset(Bindings.StyledQrCode.requireAsset("../../../../assets/logo.png"))
              },
            }}
          />
          <Bindings.NativeView
            style={Style.Object(
              dict{
                "position": Bindings.JsValue.toUnknown("absolute"),
                "width": Bindings.JsValue.toUnknown(avatarWrapper),
                "height": Bindings.JsValue.toUnknown(avatarWrapper),
                "borderRadius": Bindings.JsValue.toUnknown(avatarWrapper /. 2.),
                "backgroundColor": Bindings.JsValue.toUnknown(RescriptUi.white(t.palette)),
                "overflow": Bindings.JsValue.toUnknown("hidden"),
                "alignItems": Bindings.JsValue.toUnknown("center"),
                "justifyContent": Bindings.JsValue.toUnknown("center"),
              },
            )}
          >
            <Bindings.NativeView
              style={Style.Object(
                dict{
                  "width": Bindings.JsValue.toUnknown(avatarImage),
                  "height": Bindings.JsValue.toUnknown(avatarImage),
                  "borderRadius": Bindings.JsValue.toUnknown(avatarImage /. 2.),
                  "borderWidth": Bindings.JsValue.toUnknown(avatarBorder),
                  "borderColor": Bindings.JsValue.toUnknown(RescriptUi.white(t.palette)),
                  "overflow": Bindings.JsValue.toUnknown("hidden"),
                },
              )}
            >
              {switch avatarUri {
              | Some(uri) =>
                <Bindings.ExpoImage.Uri
                  source={{uri: uri}}
                  style={Style.Object(
                    dict{
                      "width": Bindings.JsValue.toUnknown(avatarImage -. avatarBorder *. 2.),
                      "height": Bindings.JsValue.toUnknown(avatarImage -. avatarBorder *. 2.),
                      "borderRadius": Bindings.JsValue.toUnknown(
                        (avatarImage -. avatarBorder *. 2.) /. 2.,
                      ),
                    },
                  )}
                  accessibilityIgnoresInvertColors=true
                />
              | None =>
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.flex1,
                    RescriptUi.alignCenter,
                    RescriptUi.justifyCenter,
                  ])}
                >
                  <Logo allowVariants=false width={40.} fill=variant.qrPrimary />
                </Bindings.NativeView>
              }}
            </Bindings.NativeView>
          </Bindings.NativeView>
        </Bindings.NativeView>
        <RescriptUi.EllipsizedText
          style={Style.Array([
            RescriptUi.fontMedium,
            RescriptUi.textMd,
            Style.Object(
              dict{
                "color": Bindings.JsValue.toUnknown(variant.handleColor),
                "paddingTop": Bindings.JsValue.toUnknown(12.),
                "paddingBottom": Bindings.JsValue.toUnknown(2.),
              },
            ),
          ])}
          numberOfLines={1.}
          ellipsizeMode=#middle
        >
          {React.string(`@${handle}`)}
        </RescriptUi.EllipsizedText>
      </Bindings.ExpoLinearGradient>
    </Bindings.NativeView>
  </LazyViewShot>
})
