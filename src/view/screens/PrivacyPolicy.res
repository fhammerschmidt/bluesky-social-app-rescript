type props = {}

@react.componentWithProps
let make = (_props: props) => {
  let palette = UsePalette.usePalette(#default)
  let {translate} = Lingui.useLingui()
  <Layout.ScreenView>
    <ViewHeader title={translate(Lingui.msg({message: "Privacy Policy"}))} />
    <Views.ScrollViewComponent
      style={NativeStyle.Array([Styles.s->Dict.getUnsafe("hContentRegion"), palette.view])}
    >
      <NativeView style={NativeStyle.Array([Styles.s->Dict.getUnsafe("p20")])}>
        <Text style={palette.text}>
          {Lingui.transWithComponents(
            Lingui.msg({message: "The Privacy Policy has been moved to <0/>"}),
            dict{
              "0": <LegacyLink.Inline
                style={palette.link}
                href="https://bsky.social/about/support/privacy-policy"
                text={React.string("bsky.social/about/support/privacy-policy")}
              />,
            },
          )}
        </Text>
      </NativeView>
      <NativeView style={Styles.s->Dict.getUnsafe("footerSpacer")} />
    </Views.ScrollViewComponent>
  </Layout.ScreenView>
}

let \"PrivacyPolicyScreen" = make
