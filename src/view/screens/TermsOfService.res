type props = {}

@react.componentWithProps
let make = (_props: props) => {
  let palette = UsePalette.usePalette(#default)
  let {translate} = Lingui.useLingui()
  <Layout.ScreenView>
    <ViewHeader title={translate(Lingui.msg({message: "Terms of Service"}))} />
    <Views.ScrollViewComponent
      style={NativeStyle.Array([Styles.s->Dict.getUnsafe("hContentRegion"), palette.view])}
    >
      <NativeView style={NativeStyle.Array([Styles.s->Dict.getUnsafe("p20")])}>
        <Text style={palette.text}>
          {Lingui.trans(Lingui.msg({message: "The Terms of Service have been moved to"}))}
          {React.string(" ")}
          <LegacyLink.Inline
            style={palette.link}
            href="https://bsky.social/about/support/tos"
            text={React.string("bsky.social/about/support/tos")}
          />
        </Text>
      </NativeView>
      <NativeView style={Styles.s->Dict.getUnsafe("footerSpacer")} />
    </Views.ScrollViewComponent>
  </Layout.ScreenView>
}

let \"TermsOfServiceScreen" = make
