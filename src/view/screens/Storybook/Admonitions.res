module Style = NativeStyle
module Ui = RescriptUi

let sample = "The quick brown fox jumps over the lazy dog."
type props = {}

@react.componentWithProps
let make = (_: props) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  <NativeView style={Style.Array([Ui.gapMd])}>
    {React.jsx(Typography.\"H1", {children: React.string("Admonitions")})}
    <Admonition>{React.string(sample)}</Admonition>
    <Admonition kind=#info>
      {React.string(
        "How happy the blameless vestal's lot, the world forgetting by the world forgot. ",
      )}
      <Link.InlineText
        label="test"
        to={Link.Path("https://letterboxd.com/film/eternal-sunshine-of-the-spotless-mind/")}
      >
        {React.string("Eternal sunshine of the spotless mind")}
      </Link.InlineText>
      {React.string("! Each pray'r accepted, and each wish resign'd.")}
    </Admonition>
    <Admonition kind=#tip>{React.string(sample)}</Admonition>
    <Admonition kind=#warning>{React.string(sample)}</Admonition>
    <Admonition kind=#error>{React.string(sample)}</Admonition>
    <Admonition.OuterView kind=#error>
      <Admonition.RowView>
        <Admonition.IconView />
        <Admonition.ContentView>
          <Admonition.TextView>
            {Lingui.trans(Lingui.msgTag`Something went wrong, please try again`)}
          </Admonition.TextView>
        </Admonition.ContentView>
        <Admonition.ButtonView
          color=#negative_subtle
          label={translate(Lingui.msgTag`Retry loading report options`)}
          onPress={_ => ()}
        >
          {ReactElements.RenderChild.node(
            <>
              <Button.Text>{Lingui.trans(Lingui.msgTag`Retry`)}</Button.Text>
              <Button.Icon
                icon={SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
              />
            </>,
          )}
        </Admonition.ButtonView>
      </Admonition.RowView>
    </Admonition.OuterView>
    <Admonition.OuterView kind=#tip>
      <Admonition.RowView>
        <Admonition.IconView />
        <Admonition.ContentView>
          <Admonition.TextView>
            {Lingui.transWithComponents(
              Lingui.msg({
                message: "Enable notifications for an account by visiting their profile and pressing the <0>bell icon</0> <1/>.",
              }),
              dict{
                "0": <NativeControls.TextStyleSlot
                  style={Style.Array([Ui.fontBold, Style.Object(theme.atoms.text_contrast_high)])}
                />,
                "1": React.jsx(
                  SvgIconBellRinging.\"BellRinging_Filled_Corner0_Rounded",
                  dict{
                    "size": JsValue.toUnknown("xs"),
                    "style": JsValue.toUnknown(theme.atoms.text_contrast_high),
                  },
                ),
              },
            )}
          </Admonition.TextView>
          <Admonition.TextView>
            {Lingui.transWithComponents(
              Lingui.msg({
                message: "If you want to restrict who can receive notifications for your account's activity, you can change this in <0>Settings → Privacy and Security</0>.",
              }),
              dict{
                "0": <Link.InlineText
                  label={translate(Lingui.msgTag`Privacy and Security settings`)}
                  to={Link.Route({screen: "ActivityPrivacySettings"})}
                  style={Style.Array([Ui.fontBold])}
                />,
              },
            )}
          </Admonition.TextView>
        </Admonition.ContentView>
      </Admonition.RowView>
    </Admonition.OuterView>
  </NativeView>
}

let \"Admonitions" = make
