type props = {}

let supportMessage = (\"HELP_DESK_URL": string) =>
  Lingui.msg({
    message: Lingui.macroTemplate`The support form has been moved. If you need help, please <0/> or visit ${Lingui.Text(
      \"HELP_DESK_URL",
    )} to get in touch with us.`,
  })

@react.componentWithProps
let make = (_props: props) => {
  let palette = UsePalette.usePalette(#default)
  let {translate} = Lingui.useLingui()
  let \"HELP_DESK_URL" = Constants.\"HELP_DESK_URL"
  <Layout.ScreenView>
    <ViewHeader title={translate(Lingui.msg({message: "Support"}))} />
    <Views.Centered>
      <Text
        kind=#"title-xl"
        style={NativeStyle.Array([
          palette.text,
          Styles.s->Dict.getUnsafe("p20"),
          Styles.s->Dict.getUnsafe("pb5"),
        ])}
      >
        {Lingui.trans(Lingui.msg({message: "Support"}))}
      </Text>
      <Text style={NativeStyle.Array([palette.text, Styles.s->Dict.getUnsafe("p20")])}>
        {Lingui.transWithComponents(
          supportMessage(\"HELP_DESK_URL"),
          dict{
            "0": <LegacyLink.Inline
              href={\"HELP_DESK_URL"}
              text={React.string(translate(Lingui.msg({message: "click here"})))}
              style={palette.link}
            />,
          },
        )}
      </Text>
    </Views.Centered>
  </Layout.ScreenView>
}

let \"SupportScreen" = make
