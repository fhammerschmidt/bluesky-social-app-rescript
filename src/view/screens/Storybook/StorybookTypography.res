module Style = NativeStyle
module Ui = RescriptUi

let richTextSample = "This is rich text. It can have mentions like @bsky.app or links like https://bsky.social"
type props = {}

@react.componentWithProps
let make = (_: props) => {
  let sizes = [
    ("atoms.text_4xl", Ui.text4xl),
    ("atoms.text_3xl", Ui.text3xl),
    ("atoms.text_2xl", Ui.text2xl),
    ("atoms.text_xl", Ui.textXl),
    ("atoms.text_lg", Ui.textLg),
    ("atoms.text_md", Ui.textMd),
    ("atoms.text_sm", Ui.textSm),
    ("atoms.text_xs", Ui.textXs),
    ("atoms.text_2xs", Ui.text2Xs),
  ]
  let weights = [
    ("This is regular text", [Ui.textXl]),
    ("This is regular italic text", [Ui.textXl, Ui.italic]),
    ("This is medium text", [Ui.textXl, Ui.fontMedium]),
    ("This is medium italic text", [Ui.textXl, Ui.fontMedium, Ui.italic]),
    ("This is bold text", [Ui.textXl, Ui.fontSemiBold]),
    ("This is bold italic text", [Ui.textXl, Ui.fontSemiBold, Ui.italic]),
    ("This is heavy text", [Ui.textXl, Ui.fontBold]),
    ("This is heavy italic text", [Ui.textXl, Ui.fontBold, Ui.italic]),
  ]
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.TextView selectable=true style={Style.Array([Ui.text5xl])}>
      {React.string("atoms.text_5xl")}
    </Typography.TextView>
    {React.array(
      sizes->Array.map(((label, size)) =>
        <Typography.TextView key=label style={Style.Array([size])}>
          {React.string(label)}
        </Typography.TextView>
      ),
    )}
    {React.array(
      weights->Array.map(((label, styles)) =>
        <Typography.TextView key=label style={Style.Array(styles)}>
          {React.string(label)}
        </Typography.TextView>
      ),
    )}
    {/* RichText renders already resolved facets; do not resolve them on read. */}
    <RichText value={SdkRichText.Text(richTextSample)} />
    <RichText
      selectable=true value={SdkRichText.Text(richTextSample)} style={Style.Array([Ui.textXl])}
    />
  </NativeView>
}

let \"Typography" = make
