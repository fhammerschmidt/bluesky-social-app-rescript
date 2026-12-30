module Style = NativeStyle
module Ui = RescriptUi

let colors: array<Button.color> = [
  #primary,
  #secondary,
  #secondary_inverted,
  #negative,
  #primary_subtle,
  #negative_subtle,
]

let sizes: array<Button.size> = [#tiny, #small, #large]
let globe = SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded"
let chevron = SvgIconChevron.\"ChevronLeft_Stroke2_Corner0_Rounded"

type props = {}

@react.componentWithProps
let make = (_: props) =>
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text5xl])}>
      {React.string("Buttons")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.gapMd,
        Ui.alignStart,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(350.)}),
      ])}
    >
      <Button.Stacked label="stacked" icon=globe color=#secondary style={Style.Array([Ui.flex1])}>
        {React.string("Bop it")}
      </Button.Stacked>
      <Button.Stacked
        label="stacked" icon=globe color=#negative_subtle style={Style.Array([Ui.flex1])}
      >
        {React.string("Twist it")}
      </Button.Stacked>
      <Button.Stacked label="stacked" icon=globe color=#primary style={Style.Array([Ui.flex1])}>
        {React.string("Pull it")}
      </Button.Stacked>
    </NativeView>
    {React.array(
      colors->Array.map(color =>
        <React.Fragment key={color :> string}>
          {React.array(
            sizes->Array.map(size =>
              <React.Fragment key={size :> string}>
                <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text2xl])}>
                  {React.string(`color=${(color :> string)} size=${(size :> string)}`)}
                </Typography.TextView>
                <NativeView style={Style.Array([Ui.flexRow, Ui.alignStart, Ui.gapMd])}>
                  <Button color size label="Click here">
                    <Button.Text>{React.string("Button")}</Button.Text>
                  </Button>
                  <Button disabled=true color size label="Click here">
                    <Button.Text>{React.string("Button")}</Button.Text>
                  </Button>
                  <Button color size shape=#round label="Click here">
                    <Button.Icon icon=chevron />
                  </Button>
                  <Button color size shape=#square label="Click here">
                    <Button.Icon icon=chevron />
                  </Button>
                </NativeView>
                <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd])}>
                  <Button color size label="Click here">
                    <Button.Icon icon=globe position=#left />
                    <Button.Text>{React.string("Button")}</Button.Text>
                  </Button>
                  <Button disabled=true color size label="Click here">
                    <Button.Text>{React.string("Button")}</Button.Text>
                    <Button.Icon icon=globe position=#right />
                  </Button>
                </NativeView>
              </React.Fragment>
            ),
          )}
        </React.Fragment>
      ),
    )}
  </NativeView>

let \"Buttons" = make
