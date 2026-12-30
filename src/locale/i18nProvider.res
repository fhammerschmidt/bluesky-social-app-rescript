let dateLocaleContext: React.Context.t<option<DateFns.locale>> = React.createContext(None)
ReactState.setContextDisplayName(dateLocaleContext, "DateLocaleContext")

module DateLocaleProvider = {
  let make = React.Context.provider(dateLocaleContext)
}

@react.component
let make = (~children) => {
  let dateLocale = I18n.useLocaleLanguage()
  <DateLocaleProvider value={Some(dateLocale)}>
    <Lingui.Provider i18n=Lingui.global>{children}</Lingui.Provider>
  </DateLocaleProvider>
}

let useDateLocale = () =>
  switch React.useContext(dateLocaleContext) {
  | Some(locale) => locale
  | None => JsExn.throw(JsError.make("useDateLocale must be used within an I18nProvider"))
  }
