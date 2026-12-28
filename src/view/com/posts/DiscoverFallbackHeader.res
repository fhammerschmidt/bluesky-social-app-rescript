module Style = NativeStyle

module InfoCircle = {
  type props = {size: float, style: Style.t, strokeWidth: float}
  @module("#/lib/icons") external make: React.component<props> = "InfoCircleIcon"
}

module TextLink = {
  type props = {@as("type") kind: [#"md-medium"], href: string, text: string, style: Style.t}
  @module("#/view/com/util/LegacyLink") external make: React.component<props> = "TextLink"
}

type props = {}

let \"DiscoverFallbackHeader" = React.component((_: props) => {
  let palette = ProfileSubpageHeaderUi.usePalette("default")
  <NativeView
    style={Style.Array([
      Style.Object(
        dict{
          "flexDirection": JsValue.toUnknown("row"),
          "alignItems": JsValue.toUnknown("center"),
          "paddingVertical": JsValue.toUnknown(12),
          "paddingHorizontal": JsValue.toUnknown(12),
          "borderTopWidth": JsValue.toUnknown(1),
        },
      ),
      ProfileSubpageHeaderUi.border(palette),
      ProfileSubpageHeaderUi.viewLight(palette),
    ])}
  >
    <NativeView
      style={Style.Object(
        dict{
          "width": JsValue.toUnknown(68),
          "paddingLeft": JsValue.toUnknown(12),
        },
      )}
    >
      <InfoCircle size=36.0 style=palette.textLight strokeWidth=1.5 />
    </NativeView>
    <NativeView style={Style.Object(dict{"flex": JsValue.toUnknown(1)})}>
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
    </NativeView>
  </NativeView>
})

let make = \"DiscoverFallbackHeader"
