module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/lib/routes/links") @variadic
external makeProfileLink: (AvatarPreviewUi.profileLink, array<string>) => string = "makeProfileLink"

module Link = {
  type props = {
    style: Style.t,
    to: string,
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type props = {uri: string}

let \"ViewFullThread" = React.component(({uri}: props) => {
  let theme = RescriptUi.useTheme()
  let href = React.useMemo1(() => {
    let atUri = RescriptAtproto.AtUri.make(uri)
    makeProfileLink(
      {did: RescriptAtproto.AtUri.hostname(atUri), handle: ""},
      ["post", RescriptAtproto.AtUri.rkey(atUri)],
    )
  }, [uri])
  let {translate} = Lingui.useLingui()
  <Link
    style={Style.Array([
      RescriptUi.flexRow,
      Style.Object(
        dict{"gap": Bindings.JsValue.toUnknown(10), "paddingLeft": Bindings.JsValue.toUnknown(18)},
      ),
    ])}
    to=href
    label={translate(Lingui.msgTag`View full thread`)}
  >
    {({hovered}) => <>
      {/* Offset the hover overlay to align with the content's uneven padding. */}
      <SubtleHover
        hover=hovered
        style={Style.Object(
          dict{"top": Bindings.JsValue.toUnknown(8), "bottom": Bindings.JsValue.toUnknown(-5)},
        )}
      />
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          Style.Object(dict{"width": Bindings.JsValue.toUnknown(42)}),
        ])}
      >
        <Bindings.NativeSvg.StringRoot width="4" height="40">
          <Bindings.NativeSvg.StringLine
            x1="2"
            y1="0"
            x2="2"
            y2="15"
            stroke={
              let name = RescriptUi.themeName(theme)
              let light = RescriptUi.contrast100(theme.palette)
              let dim = RescriptUi.contrast200(theme.palette)
              let dark = RescriptUi.contrast200(theme.palette)
              RescriptUi.selectThemeColor(name, {light, dim, dark})
            }
            strokeWidth="2"
          />
          <Bindings.NativeSvg.StringCircle
            cx="2" cy="22" r="1.5" fill={RescriptUi.contrast200(theme.palette)}
          />
          <Bindings.NativeSvg.StringCircle
            cx="2" cy="28" r="1.5" fill={RescriptUi.contrast200(theme.palette)}
          />
          <Bindings.NativeSvg.StringCircle
            cx="2" cy="34" r="1.5" fill={RescriptUi.contrast200(theme.palette)}
          />
        </Bindings.NativeSvg.StringRoot>
      </Bindings.NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          Style.Object(theme.atoms.text_link),
          Style.Object(
            dict{
              "paddingTop": Bindings.JsValue.toUnknown(18),
              "paddingBottom": Bindings.JsValue.toUnknown(4),
            },
          ),
        ])}
      >
        {React.string(translate(Lingui.msgTag`View full thread`))}
      </RescriptUi.Text>
    </>}
  </Link>
})

let make = \"ViewFullThread"
