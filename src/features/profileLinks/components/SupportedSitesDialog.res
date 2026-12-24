module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module Outer = {
  type nativeOptions = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

let supportedSitesInner = React.component((_props: dict<unknown>) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  // A provider can be listed once per domain; deduplicate by name then sort
  // with the active locale, using the original recognition table.
  let providers =
    ProfileLinkProviders.supportProviders->Array.filterWithIndex((provider, i) =>
      ProfileLinkProviders.supportProviders->Array.findIndex(
        other => other.name === provider.name,
      ) === i
    )
  providers->Array.sort((x, y) =>
    Bindings.JsString.localeCompareWithLocale(x.name, y.name, i18n->Lingui.locale)
  )
  <BadgeUi.DialogScrollableInner
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400.)}))}
    label={l(Lingui.msgTag`Supported sites`)}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pbLg])}>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold, RescriptUi.leadingTight])}
      >
        {Lingui.trans(Lingui.msgTag`Supported sites`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_high),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Links to these sites show as a green support button.`)}
      </RescriptUi.Text>
    </Bindings.NativeView>
    <Bindings.NativeView>
      {React.array(
        providers->Array.mapWithIndex((provider, i) =>
          <Bindings.NativeView
            key={provider.name}
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapMd,
              RescriptUi.pyMd,
              i > 0 ? RescriptUi.borderT : Style.False,
              Style.Object(t.atoms.border_contrast_low),
            ])}
          >
            {React.jsx(
              ProviderLogo.make,
              dict{
                "provider": Bindings.JsValue.toUnknown(provider),
                "size": Bindings.JsValue.toUnknown("lg"),
                "style": Bindings.JsValue.toUnknown(t.atoms.text_contrast_high),
              },
            )}
            <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
              {React.string(provider.name)}
            </RescriptUi.Text>
          </Bindings.NativeView>
        ),
      )}
    </Bindings.NativeView>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
})

type props = {control: BadgeUi.dialogControl}

let make = React.component(({control}: props) =>
  <Outer control nativeOptions={{fullHeight: true}}>
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {React.jsx(supportedSitesInner, dict{})}
  </Outer>
)

let \"SupportedSitesDialog" = make
