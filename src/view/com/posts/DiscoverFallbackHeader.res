module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module InfoCircle = {
  type props = {size: float, style: Style.t, strokeWidth: float}
  @module("#/lib/icons") external make: React.component<props> = "InfoCircleIcon"
}

module TextLink = {
  type props = {@as("type") kind: [#"md-medium"], href: string, text: string, style: Style.t}
  @module("#/view/com/util/Link") external make: React.component<props> = "TextLink"
}

type props = {}

let \"DiscoverFallbackHeader" = React.component((_: props) => {
  let palette = ProfileSubpageHeaderUi.usePalette("default")
  <Bindings.NativeView
    style={Style.Array([
      Style.Object(
        dict{
          "flexDirection": Bindings.JsValue.toUnknown("row"),
          "alignItems": Bindings.JsValue.toUnknown("center"),
          "paddingVertical": Bindings.JsValue.toUnknown(12),
          "paddingHorizontal": Bindings.JsValue.toUnknown(12),
          "borderTopWidth": Bindings.JsValue.toUnknown(1),
        },
      ),
      ProfileSubpageHeaderUi.border(palette),
      ProfileSubpageHeaderUi.viewLight(palette),
    ])}
  >
    <Bindings.NativeView
      style={Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(68),
          "paddingLeft": Bindings.JsValue.toUnknown(12),
        },
      )}
    >
      <InfoCircle size=36.0 style=palette.textLight strokeWidth=1.5 />
    </Bindings.NativeView>
    <Bindings.NativeView style={Style.Object(dict{"flex": Bindings.JsValue.toUnknown(1)})}>
      <RescriptUi.LegacyText kind=#md style=palette.text>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: "We ran out of posts from your follows. Here's the latest from <0/>.",
          }),
          dict{
            "0": <TextLink
              kind=#"md-medium"
              href="/profile/bsky.app/feed/whats-hot"
              text="Discover"
              style={ProfileSubpageHeaderUi.link(palette)}
            />,
          },
        )}
      </RescriptUi.LegacyText>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"DiscoverFallbackHeader"
