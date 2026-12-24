module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Logo = StarterPackShareUi.Logo
module Styled = Bindings.StyledQrCode.Rounded

module LazyViewShot = {
  let make = Bindings.ReactElements.lazyModule(() => Bindings.ViewShot.loadCaptureModule())
}

type innerProps = {link: string}

let \"QrCodeInner" = React.component(({link}: innerProps) => {
  let t = Ui.useTheme()
  let (logoArea, setLogoArea) = React.useState(() => Nullable.null)
  let onLogoAreaChange = area => setLogoArea(_ => area)
  let web = ProfileFollowListUi.isWeb
  <View style={Style.Object(dict{"position": Bindings.JsValue.toUnknown("relative")})}>
    {switch logoArea {
    | Nullable.Value(area) if web =>
      <View
        style={Style.Object(
          dict{
            "position": Bindings.JsValue.toUnknown("absolute"),
            "left": Bindings.JsValue.toUnknown(area.Styled.x),
            "top": Bindings.JsValue.toUnknown(area.y + 1.),
            "zIndex": Bindings.JsValue.toUnknown(1),
            "padding": Bindings.JsValue.toUnknown(4),
          },
        )}
      >
        <Logo allowVariants=false width={area.width - 14.} height={area.height - 14.} />
      </View>
    | _ => React.null
    }}
    <Styled
      data=link
      style={Style.Array([
        Ui.roundedSm,
        Style.Object(
          dict{
            "height": Bindings.JsValue.toUnknown(225),
            "width": Bindings.JsValue.toUnknown(225),
            "backgroundColor": Bindings.JsValue.toUnknown("#f3f3f3"),
          },
        ),
      ])}
      pieceSize={web ? 8. : 6.}
      padding=20.
      pieceBorderRadius={web ? 4.5 : 3.5}
      outerEyesOptions={{
        topLeft: {borderRadius: [12., 12., 0., 12.], color: t.palette.primary_500},
        topRight: {borderRadius: [12., 12., 12., 0.], color: t.palette.primary_500},
        bottomLeft: {borderRadius: [12., 0., 12., 12.], color: t.palette.primary_500},
      }}
      innerEyesOptions={{borderRadius: 3.}}
      logo={
        let href = Bindings.StyledQrCode.Asset(
          Bindings.StyledQrCode.requireAsset("../../../assets/logo.png"),
        )
        web
          ? {href, onChange: onLogoAreaChange, padding: 28., hidePieces: true}
          : {href, padding: 2., scale: 0.95, hidePieces: true}
      }
    />
  </View>
})

module Inner = {
  let make = \"QrCodeInner"
}

type props = {
  starterPack: StarterPackQueryContext.pack,
  link: string,
  ref: Bindings.ReactRef.t<Bindings.ViewShot.instance>,
}

let \"QrCode" = React.component(({starterPack, link, ref}: props) =>
  switch LexiconBindings.asType(
    LexiconBindings.starterPack,
    RescriptAtproto.StarterPackView.record(starterPack),
  ) {
  | Nullable.Value(record) =>
    <LazyViewShot ref>
      <ProfileStarterPacksUi.Gradient
        style={Style.Array([
          Style.Object(
            dict{
              "width": Bindings.JsValue.toUnknown(300),
              "minHeight": Bindings.JsValue.toUnknown(390),
            },
          ),
          Ui.alignCenter,
          Ui.pxSm,
          Ui.pyXl,
          Ui.roundedSm,
          Ui.justifyBetween,
          Ui.gapMd,
        ])}
      >
        <View style={Style.Array([Ui.gapSm])}>
          <Ui.Text
            style={Style.Array([
              Ui.fontSemiBold,
              Ui.text3xl,
              Ui.textCenter,
              Style.Object(dict{"color": Bindings.JsValue.toUnknown("white")}),
            ])}
          >
            {React.string(record.name)}
          </Ui.Text>
        </View>
        <View style={Style.Array([Ui.gapXl, Ui.alignCenter])}>
          <Ui.Text
            style={Style.Array([
              Ui.fontSemiBold,
              Ui.textCenter,
              Style.Object(
                dict{
                  "color": Bindings.JsValue.toUnknown("white"),
                  "fontSize": Bindings.JsValue.toUnknown(18),
                },
              ),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Join the conversation`)}
          </Ui.Text>
          <View style={Style.Array([Ui.roundedSm, Ui.overflowHidden])}>
            <Inner link />
          </View>
          <Ui.Text
            style={Style.Array([
              Ui.flex,
              Ui.flexRow,
              Ui.alignCenter,
              Ui.fontSemiBold,
              Style.Object(
                dict{
                  "color": Bindings.JsValue.toUnknown("white"),
                  "fontSize": Bindings.JsValue.toUnknown(18),
                  "gap": Bindings.JsValue.toUnknown(6),
                },
              ),
            ])}
          >
            {Lingui.transWithComponents(
              Lingui.msgTag`on<0><1/><2><3/></2></0>`,
              dict{
                "0": <View
                  style={Style.Array([
                    Ui.flexRow,
                    Ui.alignCenter,
                    Style.Object(dict{"gap": Bindings.JsValue.toUnknown(6)}),
                  ])}
                />,
                "1": <Logo allowVariants=false width=25. fill="white" />,
                "2": <View
                  style={Style.Array([
                    Style.Object(dict{"marginTop": Bindings.JsValue.toUnknown(3.5)}),
                  ])}
                />,
                "3": <StarterPackShareUi.Logotype width=72. fill="white" />,
              },
            )}
          </Ui.Text>
        </View>
      </ProfileStarterPacksUi.Gradient>
    </LazyViewShot>
  | _ => React.null
  }
)

let make = \"QrCode"
