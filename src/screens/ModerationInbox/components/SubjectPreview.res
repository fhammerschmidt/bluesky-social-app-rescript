module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
// TODO These are placeholder values. -dsb
let \"POSTED_AT" = Date.makeWithYMD(~year=2026, ~month=7, ~day=8)

@react.component
let make = () => {
  let t = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  // TODO These are placeholder values. -dsb
  // Preserve named ICU interpolations until placeholder data is replaced.
  let handle = Bindings.JsValue.toString("@deleteme01.bsky.social")
  let post = Bindings.JsValue.toString("@deleteme01.bsky.social lorem ipsum dolor sit amet…")
  // TODO The last view is a placeholder for a button. -dsb
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.pLg,
      RescriptUi.gapSm,
      RescriptUi.roundedMd,
      RescriptUi.border,
      Style.Object(t.atoms.bg),
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
      {Lingui.trans(Lingui.msgTag`Reply to ${Lingui.Text(handle)}`)}
    </RescriptUi.Text>
    <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.msgTag`“${Lingui.Text(post)}”`)}
    </RescriptUi.Text>
    <RescriptUi.Text
      style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
    >
      {Lingui.trans(
        Lingui.msgTag`Posted ${Lingui.Text(
          Lingui.dateWithParts(
            i18n,
            \"POSTED_AT",
            {month: #short, day: #numeric, year: Some(#numeric)},
          ),
        )}`,
      )}
    </RescriptUi.Text>
    <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
      <Bindings.NativeView
        accessibilityElementsHidden=true
        importantForAccessibility=#"no-hide-descendants"
        style={Style.Array([
          RescriptUi.pySm,
          RescriptUi.pxMd,
          RescriptUi.roundedFull,
          Style.Object(RescriptUi.bgContrast50(t.atoms)),
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
        >
          {Lingui.trans(Lingui.msgTag`Open post`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    </Bindings.NativeView>
  </Bindings.NativeView>
}

let \"SubjectPreview" = make
