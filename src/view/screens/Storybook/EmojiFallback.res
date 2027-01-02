module Style = NativeStyle
module Ui = RescriptUi

let multiline = ("Plain line before\nLine with emoji ", "🎉🦋", " here\nPlain line after")
let name = ("Samuel ", "🦋", " Newman")

module Measured = {
  @react.component
  let make = (~testID, ~label, ~style, ~numberOfLines=?, ~children) => {
    let theme = Ui.useTheme()
    let (lines, setLines) = ReactState.useArrayState([])
    let (height, setHeight) = ReactState.useFloatState(0.)
    let formatted =
      lines
      ->Array.mapWithIndex((line: NativeEvents.textLayoutLine, index) =>
        `L${Int.toString(index)} y=${line.y->Float.toFixed(
            ~digits=2,
          )} h=${line.height->Float.toFixed(~digits=2)} base=${(line.y + line.ascender)
            ->Float.toFixed(~digits=2)}`
      )
      ->Array.join("\n")
    <NativeView style={Style.Array([Ui.flex1, Ui.gapXs])}>
      <Typography.TextView
        style={Style.Array([Ui.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
      >
        {React.string(label)}
      </Typography.TextView>
      <Typography.TextView
        testID
        ?numberOfLines
        style={Style.Array([
          style,
          Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_100)}),
        ])}
        onLayout={e => setHeight(e.nativeEvent.layout.height)}
        onTextLayout={e => setLines(e.nativeEvent["lines"])}
      >
        {children}
      </Typography.TextView>
      <Typography.TextView
        testID={`${testID}-metrics`} style={Style.Array([Alf.atoms->Dict.getUnsafe("text_2xs")])}
      >
        {React.string(`h=${height->Float.toFixed(~digits=2)}\n${formatted}`)}
      </Typography.TextView>
    </NativeView>
  }
}

module Case = {
  @react.component
  let make = (~testID, ~title, ~style, ~text: (string, string, string), ~numberOfLines=?) => {
    let (before, emoji, after) = text
    <NativeView style={Style.Array([Ui.gapSm])}>
      <Typography.TextView style={Style.Array([Ui.fontBold])}>
        {React.string(title)}
      </Typography.TextView>
      <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd])}>
        <Measured testID={`${testID}-system`} label="system font emoji" style ?numberOfLines>
          {React.string(before)}
          <Ui.Span style={Style.Object(dict{"fontFamily": JsValue.toUnknown("System")})}>
            {React.string(emoji)}
          </Ui.Span>
          {React.string(after)}
        </Measured>
        <Measured testID={`${testID}-fallback`} label="font fallback" style ?numberOfLines>
          {React.string(before ++ emoji ++ after)}
        </Measured>
      </NativeView>
    </NativeView>
  }
}

// Dev QA for APP-4338. On iOS both font paths should have matching metrics.
@react.component
let make = () =>
  <NativeView style={Style.Array([Ui.gapXl])}>
    <Case
      testID="body"
      title="Post body (text_md, leading_snug)"
      style={Style.Array([Ui.textMd, Ui.leadingSnug])}
      text=multiline
    />
    <Case
      testID="name"
      title="Display name (text_md, semibold, leading_tight, 1 line)"
      style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingTight])}
      text=name
      numberOfLines=1.
    />
    <Case
      testID="nolh"
      title="No lineHeight (text_md)"
      style={Style.Array([Ui.textMd, Style.Object(dict{"lineHeight": JsValue.toUnknown(None)})])}
      text=multiline
    />
  </NativeView>

let \"EmojiFallback" = make
