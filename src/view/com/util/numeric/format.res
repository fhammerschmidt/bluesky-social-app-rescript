let formatCount = (i18n, num) =>
  Lingui.numberCompactTrunc(
    i18n,
    num,
    {notation: #compact, maximumFractionDigits: 1, roundingMode: #trunc},
  )
