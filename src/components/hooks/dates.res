let useFormatDistance = () => {
  let locale = I18nProvider.useDateLocale()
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
