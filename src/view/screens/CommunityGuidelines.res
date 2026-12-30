type props = {}

@react.componentWithProps
let make = (_props: props) => {
  let palette = UsePalette.usePalette(#default)
  let {translate} = Lingui.useLingui()
  <Layout.ScreenView>
    <ViewHeader title={translate(Lingui.msg({message: "Community Guidelines"}))} />
    <Views.ScrollViewComponent
      style={NativeStyle.Array([Styles.s->Dict.getUnsafe("hContentRegion"), palette.view])}
    >
      <NativeView style={NativeStyle.Array([Styles.s->Dict.getUnsafe("p20")])}>
        <Text style={palette.text}>
          {Lingui.transWithComponents(
            Lingui.msg({message: "The Community Guidelines have been moved to <0/>"}),
            dict{
              "0": <LegacyLink.Inline
                style={palette.link}
                href="https://bsky.social/about/support/community-guidelines"
                text={React.string("bsky.social/about/support/community-guidelines")}
              />,
            },
          )}
        </Text>
      </NativeView>
      <NativeView style={Styles.s->Dict.getUnsafe("footerSpacer")} />
    </Views.ScrollViewComponent>
  </Layout.ScreenView>
}

let \"CommunityGuidelinesScreen" = make
