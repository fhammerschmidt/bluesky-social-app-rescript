// Preserve the ordered native side-effect import sequence.
@module external nativePolyfills: unknown = "#/locale/i18nNativePolyfills"
let _ = nativePolyfills

type preload =
  | Default
  | WithDate(unit => promise<(DateFns.locale, unknown, unknown, unknown)>)
  | WithoutDate(unit => promise<array<unknown>>)

let selectLocale = (locale: Languages.appLanguage) =>
  switch locale {
  // Aragonese DisplayNames data is unavailable; use Spanish as in the catalog policy.
  | #an => (
      LocaleCatalogs.an,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.es),
            import(LocaleFormatImports.pluralAn),
            import(LocaleFormatImports.numberAn),
            import(LocaleFormatImports.displayEs),
          )),
      ),
    )
  | #ast => (
      LocaleCatalogs.ast,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.es),
            import(LocaleFormatImports.pluralAst),
            import(LocaleFormatImports.numberAst),
            import(LocaleFormatImports.displayAst),
          )),
      ),
    )
  | #ca => (
      LocaleCatalogs.ca,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ca),
            import(LocaleFormatImports.pluralCa),
            import(LocaleFormatImports.numberCa),
            import(LocaleFormatImports.displayCa),
          )),
      ),
    )
  | #cs => (
      LocaleCatalogs.cs,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.cs),
            import(LocaleFormatImports.pluralCs),
            import(LocaleFormatImports.numberCs),
            import(LocaleFormatImports.displayCs),
          )),
      ),
    )
  | #cy => (
      LocaleCatalogs.cy,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.cy),
            import(LocaleFormatImports.pluralCy),
            import(LocaleFormatImports.numberCy),
            import(LocaleFormatImports.displayCy),
          )),
      ),
    )
  | #da => (
      LocaleCatalogs.da,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.da),
            import(LocaleFormatImports.pluralDa),
            import(LocaleFormatImports.numberDa),
            import(LocaleFormatImports.displayDa),
          )),
      ),
    )
  | #de => (
      LocaleCatalogs.de,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.de),
            import(LocaleFormatImports.pluralDe),
            import(LocaleFormatImports.numberDe),
            import(LocaleFormatImports.displayDe),
          )),
      ),
    )
  | #el => (
      LocaleCatalogs.el,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.el),
            import(LocaleFormatImports.pluralEl),
            import(LocaleFormatImports.numberEl),
            import(LocaleFormatImports.displayEl),
          )),
      ),
    )
  | #"en-GB" => (
      LocaleCatalogs.enGB,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.enGB),
            import(LocaleFormatImports.pluralEn),
            import(LocaleFormatImports.numberEnGB),
            import(LocaleFormatImports.displayEnGB),
          )),
      ),
    )
  | #eo => (
      LocaleCatalogs.eo,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.eo),
            import(LocaleFormatImports.pluralEo),
            import(LocaleFormatImports.numberEo),
            import(LocaleFormatImports.displayEo),
          )),
      ),
    )
  | #es => (
      LocaleCatalogs.es,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.es),
            import(LocaleFormatImports.pluralEs),
            import(LocaleFormatImports.numberEs),
            import(LocaleFormatImports.displayEs),
          )),
      ),
    )
  | #eu => (
      LocaleCatalogs.eu,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.eu),
            import(LocaleFormatImports.pluralEu),
            import(LocaleFormatImports.numberEu),
            import(LocaleFormatImports.displayEu),
          )),
      ),
    )
  | #fi => (
      LocaleCatalogs.fi,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.fi),
            import(LocaleFormatImports.pluralFi),
            import(LocaleFormatImports.numberFi),
            import(LocaleFormatImports.displayFi),
          )),
      ),
    )
  | #fr => (
      LocaleCatalogs.fr,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.fr),
            import(LocaleFormatImports.pluralFr),
            import(LocaleFormatImports.numberFr),
            import(LocaleFormatImports.displayFr),
          )),
      ),
    )
  | #fy => (
      LocaleCatalogs.fy,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.fy),
            import(LocaleFormatImports.pluralFy),
            import(LocaleFormatImports.numberFy),
            import(LocaleFormatImports.displayFy),
          )),
      ),
    )
  | #ga => (
      LocaleCatalogs.ga,
      WithoutDate(
        () =>
          Promise.all([
            import(LocaleFormatImports.pluralGa),
            import(LocaleFormatImports.numberGa),
            import(LocaleFormatImports.displayGa),
          ]),
      ),
    )
  | #gd => (
      LocaleCatalogs.gd,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.gd),
            import(LocaleFormatImports.pluralGd),
            import(LocaleFormatImports.numberGd),
            import(LocaleFormatImports.displayGd),
          )),
      ),
    )
  | #gl => (
      LocaleCatalogs.gl,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.gl),
            import(LocaleFormatImports.pluralGl),
            import(LocaleFormatImports.numberGl),
            import(LocaleFormatImports.displayGl),
          )),
      ),
    )
  | #hi => (
      LocaleCatalogs.hi,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.hi),
            import(LocaleFormatImports.pluralHi),
            import(LocaleFormatImports.numberHi),
            import(LocaleFormatImports.displayHi),
          )),
      ),
    )
  | #hu => (
      LocaleCatalogs.hu,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.hu),
            import(LocaleFormatImports.pluralHu),
            import(LocaleFormatImports.numberHu),
            import(LocaleFormatImports.displayHu),
          )),
      ),
    )
  | #ia => (
      LocaleCatalogs.ia,
      WithoutDate(
        () =>
          Promise.all([
            import(LocaleFormatImports.pluralIa),
            import(LocaleFormatImports.numberIa),
            import(LocaleFormatImports.displayIa),
          ]),
      ),
    )
  | #id => (
      LocaleCatalogs.id,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.id),
            import(LocaleFormatImports.pluralId),
            import(LocaleFormatImports.numberId),
            import(LocaleFormatImports.displayId),
          )),
      ),
    )
  | #it => (
      LocaleCatalogs.it,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.it),
            import(LocaleFormatImports.pluralIt),
            import(LocaleFormatImports.numberIt),
            import(LocaleFormatImports.displayIt),
          )),
      ),
    )
  | #ja => (
      LocaleCatalogs.ja,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ja),
            import(LocaleFormatImports.pluralJa),
            import(LocaleFormatImports.numberJa),
            import(LocaleFormatImports.displayJa),
          )),
      ),
    )
  | #km => (
      LocaleCatalogs.km,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.km),
            import(LocaleFormatImports.pluralKm),
            import(LocaleFormatImports.numberKm),
            import(LocaleFormatImports.displayKm),
          )),
      ),
    )
  | #ko => (
      LocaleCatalogs.ko,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ko),
            import(LocaleFormatImports.pluralKo),
            import(LocaleFormatImports.numberKo),
            import(LocaleFormatImports.displayKo),
          )),
      ),
    )
  | #ne => (
      LocaleCatalogs.ne,
      WithoutDate(
        () =>
          Promise.all([
            import(LocaleFormatImports.pluralNe),
            import(LocaleFormatImports.numberNe),
            import(LocaleFormatImports.displayNe),
          ]),
      ),
    )
  | #nl => (
      LocaleCatalogs.nl,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.nl),
            import(LocaleFormatImports.pluralNl),
            import(LocaleFormatImports.numberNl),
            import(LocaleFormatImports.displayNl),
          )),
      ),
    )
  | #pl => (
      LocaleCatalogs.pl,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.pl),
            import(LocaleFormatImports.pluralPl),
            import(LocaleFormatImports.numberPl),
            import(LocaleFormatImports.displayPl),
          )),
      ),
    )
  | #"pt-BR" => (
      LocaleCatalogs.ptBR,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ptBR),
            import(LocaleFormatImports.pluralPt),
            import(LocaleFormatImports.numberPt),
            import(LocaleFormatImports.displayPt),
          )),
      ),
    )
  | #"pt-PT" => (
      LocaleCatalogs.ptPT,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.pt),
            import(LocaleFormatImports.pluralPtPT),
            import(LocaleFormatImports.numberPtPT),
            import(LocaleFormatImports.displayPtPT),
          )),
      ),
    )
  | #ro => (
      LocaleCatalogs.ro,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ro),
            import(LocaleFormatImports.pluralRo),
            import(LocaleFormatImports.numberRo),
            import(LocaleFormatImports.displayRo),
          )),
      ),
    )
  | #ru => (
      LocaleCatalogs.ru,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.ru),
            import(LocaleFormatImports.pluralRu),
            import(LocaleFormatImports.numberRu),
            import(LocaleFormatImports.displayRu),
          )),
      ),
    )
  | #sv => (
      LocaleCatalogs.sv,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.sv),
            import(LocaleFormatImports.pluralSv),
            import(LocaleFormatImports.numberSv),
            import(LocaleFormatImports.displaySv),
          )),
      ),
    )
  | #th => (
      LocaleCatalogs.th,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.th),
            import(LocaleFormatImports.pluralTh),
            import(LocaleFormatImports.numberTh),
            import(LocaleFormatImports.displayTh),
          )),
      ),
    )
  | #tr => (
      LocaleCatalogs.tr,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.tr),
            import(LocaleFormatImports.pluralTr),
            import(LocaleFormatImports.numberTr),
            import(LocaleFormatImports.displayTr),
          )),
      ),
    )
  | #uk => (
      LocaleCatalogs.uk,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.uk),
            import(LocaleFormatImports.pluralUk),
            import(LocaleFormatImports.numberUk),
            import(LocaleFormatImports.displayUk),
          )),
      ),
    )
  | #vi => (
      LocaleCatalogs.vi,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.vi),
            import(LocaleFormatImports.pluralVi),
            import(LocaleFormatImports.numberVi),
            import(LocaleFormatImports.displayVi),
          )),
      ),
    )
  | #"zh-Hans-CN" => (
      LocaleCatalogs.zhCN,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.zhCN),
            import(LocaleFormatImports.pluralZh),
            import(LocaleFormatImports.numberZh),
            import(LocaleFormatImports.displayZh),
          )),
      ),
    )
  | #"zh-Hant-HK" => (
      LocaleCatalogs.zhHK,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.zhHK),
            import(LocaleFormatImports.pluralZh),
            import(LocaleFormatImports.numberYueHant),
            import(LocaleFormatImports.displayYueHant),
          )),
      ),
    )
  | #"zh-Hant-TW" => (
      LocaleCatalogs.zhTW,
      WithDate(
        () =>
          JsPromise.all4((
            import(DateFnsLocales.zhTW),
            import(LocaleFormatImports.pluralZh),
            import(LocaleFormatImports.numberZhHant),
            import(LocaleFormatImports.displayZhHant),
          )),
      ),
    )
  | _ => (LocaleCatalogs.en, Default)
  }

// Native catalogs activate synchronously before their Intl/date-fns data loads.
let dynamicActivate = async locale => {
  let (messages, preload) = selectLocale(locale)
  Lingui.loadAndActivate(Lingui.global, {locale: (locale :> string), messages})
  switch preload {
  | Default => Some(DateFnsLocales.enUS)
  | WithDate(load) =>
    let (dateLocale, _, _, _) = await load()
    Some(dateLocale)
  | WithoutDate(load) =>
    let _ = await load()
    None
  }
}

let useLocaleLanguage = () => {
  let {appLanguage} = LanguagePreferences.useLanguagePrefs()
  let (dateLocale, dispatch) = ReactState.useDataDispatchState(DateFnsLocales.enUS)
  let setDateLocale = ReactState.dispatchValue(dispatch)
  React.useEffect1(() => {
    let sanitized = LocaleHelpers.sanitizeAppLanguageSetting(appLanguage)
    dynamicActivate(sanitized)
    ->Promise.thenResolve(locale => setDateLocale(locale->Option.getOr(DateFnsLocales.enUS)))
    ->ignore
    None
  }, [appLanguage])
  dateLocale
}
