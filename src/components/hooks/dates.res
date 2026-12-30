@module("#/locale/i18nProvider") external useDateLocale: unit => DateFns.locale = "useDateLocale"

let useFormatDistance = () => {
  let locale = useDateLocale()
  React.useCallback1(
    (date, baseDate, options) =>
      DateFns.formatDistance(
        date,
        baseDate,
        ObjectSpread.copyUpdate(options, () => {"locale": locale}),
      ),
    [locale],
  )
}
