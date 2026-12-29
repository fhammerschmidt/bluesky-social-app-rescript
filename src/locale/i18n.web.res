type pending =
  | OnlyMessages(promise<Lingui.messages>)
  | WithDate(promise<(Lingui.messages, DateFns.locale)>)

let loadLocale = (locale: Languages.appLanguage) =>
  switch locale {
  | #an => WithDate(Promise.all2((import(LocaleCatalogs.an), import(DateFnsLocales.es))))
  | #ast => WithDate(Promise.all2((import(LocaleCatalogs.ast), import(DateFnsLocales.es))))
  | #ca => WithDate(Promise.all2((import(LocaleCatalogs.ca), import(DateFnsLocales.ca))))
  | #cs => WithDate(Promise.all2((import(LocaleCatalogs.cs), import(DateFnsLocales.cs))))
  | #cy => WithDate(Promise.all2((import(LocaleCatalogs.cy), import(DateFnsLocales.cy))))
  | #da => WithDate(Promise.all2((import(LocaleCatalogs.da), import(DateFnsLocales.da))))
  | #de => WithDate(Promise.all2((import(LocaleCatalogs.de), import(DateFnsLocales.de))))
  | #el => WithDate(Promise.all2((import(LocaleCatalogs.el), import(DateFnsLocales.el))))
  | #"en-GB" => WithDate(Promise.all2((import(LocaleCatalogs.enGB), import(DateFnsLocales.enGB))))
  | #eo => WithDate(Promise.all2((import(LocaleCatalogs.eo), import(DateFnsLocales.eo))))
  | #es => WithDate(Promise.all2((import(LocaleCatalogs.es), import(DateFnsLocales.es))))
  | #eu => WithDate(Promise.all2((import(LocaleCatalogs.eu), import(DateFnsLocales.eu))))
  | #fi => WithDate(Promise.all2((import(LocaleCatalogs.fi), import(DateFnsLocales.fi))))
  | #fr => WithDate(Promise.all2((import(LocaleCatalogs.fr), import(DateFnsLocales.fr))))
  | #fy => WithDate(Promise.all2((import(LocaleCatalogs.fy), import(DateFnsLocales.fy))))
  | #ga => OnlyMessages(import(LocaleCatalogs.ga))
  | #gd => WithDate(Promise.all2((import(LocaleCatalogs.gd), import(DateFnsLocales.gd))))
  | #gl => WithDate(Promise.all2((import(LocaleCatalogs.gl), import(DateFnsLocales.gl))))
  | #hi => WithDate(Promise.all2((import(LocaleCatalogs.hi), import(DateFnsLocales.hi))))
  | #hu => WithDate(Promise.all2((import(LocaleCatalogs.hu), import(DateFnsLocales.hu))))
  | #ia => OnlyMessages(import(LocaleCatalogs.ia))
  | #id => WithDate(Promise.all2((import(LocaleCatalogs.id), import(DateFnsLocales.id))))
  | #it => WithDate(Promise.all2((import(LocaleCatalogs.it), import(DateFnsLocales.it))))
  | #ja => WithDate(Promise.all2((import(LocaleCatalogs.ja), import(DateFnsLocales.ja))))
  | #km => WithDate(Promise.all2((import(LocaleCatalogs.km), import(DateFnsLocales.km))))
  | #ko => WithDate(Promise.all2((import(LocaleCatalogs.ko), import(DateFnsLocales.ko))))
  | #ne => OnlyMessages(import(LocaleCatalogs.ne))
  | #nl => WithDate(Promise.all2((import(LocaleCatalogs.nl), import(DateFnsLocales.nl))))
  | #pl => WithDate(Promise.all2((import(LocaleCatalogs.pl), import(DateFnsLocales.pl))))
  | #"pt-BR" => WithDate(Promise.all2((import(LocaleCatalogs.ptBR), import(DateFnsLocales.ptBR))))
  | #"pt-PT" => WithDate(Promise.all2((import(LocaleCatalogs.ptPT), import(DateFnsLocales.pt))))
  | #ro => WithDate(Promise.all2((import(LocaleCatalogs.ro), import(DateFnsLocales.ro))))
  | #ru => WithDate(Promise.all2((import(LocaleCatalogs.ru), import(DateFnsLocales.ru))))
  | #sv => WithDate(Promise.all2((import(LocaleCatalogs.sv), import(DateFnsLocales.sv))))
  | #th => WithDate(Promise.all2((import(LocaleCatalogs.th), import(DateFnsLocales.th))))
  | #tr => WithDate(Promise.all2((import(LocaleCatalogs.tr), import(DateFnsLocales.tr))))
  | #uk => WithDate(Promise.all2((import(LocaleCatalogs.uk), import(DateFnsLocales.uk))))
  | #vi => WithDate(Promise.all2((import(LocaleCatalogs.vi), import(DateFnsLocales.vi))))
  | #"zh-Hans-CN" =>
    WithDate(Promise.all2((import(LocaleCatalogs.zhCN), import(DateFnsLocales.zhCN))))
  | #"zh-Hant-HK" =>
    WithDate(Promise.all2((import(LocaleCatalogs.zhHK), import(DateFnsLocales.zhHK))))
  | #"zh-Hant-TW" =>
    WithDate(Promise.all2((import(LocaleCatalogs.zhTW), import(DateFnsLocales.zhTW))))
  | _ => OnlyMessages(import(LocaleCatalogs.en))
  }

// On web, activate only after both lazy imports have completed.
let dynamicActivate = async locale => {
  let (messages, dateLocale) = switch loadLocale(locale) {
  | OnlyMessages(pending) => (await pending, DateFnsLocales.enUS)
  | WithDate(pending) => await pending
  }
  Lingui.load(Lingui.global, locale :> string, messages)
  Lingui.activate(Lingui.global, locale :> string)
  Some(dateLocale)
}

let useLocaleLanguage = () => {
  let {appLanguage} = LanguagePreferences.useLanguagePrefs()
  let (dateLocale, dispatch) = ReactState.useDataDispatchState(DateFnsLocales.enUS)
  let setDateLocale = ReactState.dispatchValue(dispatch)
  React.useEffect1(() => {
    let sanitized = LocaleHelpers.sanitizeAppLanguageSetting(appLanguage)
    BrowserGeometry.setLang(
      BrowserGeometry.document->BrowserGeometry.documentElement,
      sanitized :> string,
    )
    dynamicActivate(sanitized)
    ->Promise.thenResolve(locale => setDateLocale(locale->Option.getOr(DateFnsLocales.enUS)))
    ->ignore
    None
  }, [appLanguage])
  dateLocale
}
