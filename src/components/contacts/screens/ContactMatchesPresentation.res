module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module HeaderComponent = {
  type props = {
    titleText: React.element,
    largeTitle?: bool,
    subtitleText?: React.element,
    children?: React.element,
    hasContentAbove?: bool,
  }

  let make = React.component((
    {titleText, ?largeTitle, ?subtitleText, ?children, ?hasContentAbove}: props,
  ) => {
    let gutter = ContactVerificationUi.useGutters((0., #wide))
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        gutter,
        RescriptUi.pbMd,
        RescriptUi.gapSm,
        hasContentAbove->Option.getOr(false)
          ? Style.Array([
              RescriptUi.pt4xl,
              RescriptUi.borderT,
              Style.Object(t.atoms.border_contrast_low),
            ])
          : RescriptUi.ptMd,
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.justifyBetween])}
      >
        <RescriptUi.Text
          style={Style.Array([
            largeTitle->Option.getOr(false) ? RescriptUi.text3xl : RescriptUi.textXl,
            RescriptUi.fontBold,
          ])}
        >
          {titleText}
        </RescriptUi.Text>
        {children->Option.getOr(Bindings.ReactElements.undefined)}
      </Bindings.NativeView>
      {switch subtitleText {
      | Some(text) if Bindings.JsValue.isTruthy(text) =>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            Style.Object(t.atoms.text_contrast_medium),
            RescriptUi.leadingSnug,
          ])}
        >
          {text}
        </RescriptUi.Text>
      | Some(text) => text
      | None => Bindings.ReactElements.undefined
      }}
    </Bindings.NativeView>
  })
}

let \"Header" = HeaderComponent.make

module SearchEmptyStateComponent = {
  type props = {query: string}

  let make = React.component(({query}: props) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexCol,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.gapLg,
        RescriptUi.pt5xl,
        RescriptUi.px5xl,
      ])}
    >
      {React.jsx(
        SvgIconMagnifyingGlass.\"MagnifyingGlassX_Stroke2_Corner0_Rounded_Large",
        dict{
          "width": Bindings.JsValue.toUnknown(64),
          "style": Bindings.JsValue.toUnknown([RescriptUi.textContrastLow(t.atoms)]),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_medium),
          RescriptUi.textCenter,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`No contacts with the name “${Lingui.Text(query)}” found`)}
      </RescriptUi.Text>
    </Bindings.NativeView>
  })
}

let \"SearchEmptyState" = SearchEmptyStateComponent.make

module TotallyEmptyStateComponent = {
  type props = {}

  let make = React.component((_props: props) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexCol,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.gapLg,
        Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(140)}),
        RescriptUi.px5xl,
      ])}
    >
      {React.jsx(
        SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded_Large",
        dict{
          "width": Bindings.JsValue.toUnknown(64),
          "style": Bindings.JsValue.toUnknown([RescriptUi.textContrastLow(t.atoms)]),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textXl,
          RescriptUi.fontBold,
          RescriptUi.leadingSnug,
          RescriptUi.textCenter,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`No contacts found`)}
      </RescriptUi.Text>
    </Bindings.NativeView>
  })
}

let \"TotallyEmptyState" = TotallyEmptyStateComponent.make
