module Style = NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = NativeView
module Logo = StarterPackShareUi.Logo
module Styled = StyledQrCode.Rounded

module LazyViewShot = {
  let make = ReactElements.lazyModule(() => ViewShot.loadCaptureModule())
}

type innerProps = {link: string}

let \"QrCodeInner" = React.component(({link}: innerProps) => {
  let t = Ui.useTheme()
  let (logoArea, setLogoArea) = React.useState(() => Nullable.null)
  let onLogoAreaChange = area => setLogoArea(_ => area)
  let web = ProfileFollowListUi.isWeb
  <View style={Style.Object(dict{"position": JsValue.toUnknown("relative")})}>
    {switch logoArea {
    | Nullable.Value(area) if web =>
      <View
        style={Style.Object(
          dict{
            "position": JsValue.toUnknown("absolute"),
            "left": JsValue.toUnknown(area.Styled.x),
            "top": JsValue.toUnknown(area.y + 1.),
            "zIndex": JsValue.toUnknown(1),
            "padding": JsValue.toUnknown(4),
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
            "height": JsValue.toUnknown(225),
            "width": JsValue.toUnknown(225),
            "backgroundColor": JsValue.toUnknown("#f3f3f3"),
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
        let href = StyledQrCode.Asset(StyledQrCode.requireAsset("../../../assets/logo.png"))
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
  ref: ReactRef.t<ViewShot.instance>,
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
              "width": JsValue.toUnknown(300),
              "minHeight": JsValue.toUnknown(390),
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
              Style.Object(dict{"color": JsValue.toUnknown("white")}),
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
                  "color": JsValue.toUnknown("white"),
                  "fontSize": JsValue.toUnknown(18),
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
                  "color": JsValue.toUnknown("white"),
                  "fontSize": JsValue.toUnknown(18),
                  "gap": JsValue.toUnknown(6),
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
                    Style.Object(dict{"gap": JsValue.toUnknown(6)}),
                  ])}
                />,
                "1": <Logo allowVariants=false width=25. fill="white" />,
                "2": <View
                  style={Style.Array([Style.Object(dict{"marginTop": JsValue.toUnknown(3.5)})])}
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
