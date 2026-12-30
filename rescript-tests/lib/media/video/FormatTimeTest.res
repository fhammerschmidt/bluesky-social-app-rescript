// Local pilot only; preserve the independent original TypeScript test suite.
module Jest = {
  type assertion<'a>

  @module("@jest/globals") external describe: (string, unit => unit) => unit = "describe"
  @module("@jest/globals") external it: (string, unit => unit) => unit = "it"
  @module("@jest/globals") external expect: 'a => assertion<'a> = "expect"
  @send external toBe: (assertion<'a>, 'a) => unit = "toBe"
}

Jest.describe("formatTime", () => {
  Jest.it("formats seconds as minutes and seconds", () => {
    FormatTime.formatTime(0.)->Jest.expect->Jest.toBe("0:00")
    FormatTime.formatTime(65.)->Jest.expect->Jest.toBe("1:05")
  })

  Jest.it("rounds fractional seconds", () =>
    FormatTime.formatTime(12.5)->Jest.expect->Jest.toBe("0:13")
  )

  Jest.it("handles an unknown duration", () =>
    FormatTime.formatTime(Float.Constants.nan)->Jest.expect->Jest.toBe("--")
  )
})

Jest.it("preserves negative durations and non-finite numeric behavior", () => {
  FormatTime.formatTime(-0.49)->Jest.expect->Jest.toBe("0:00")
  FormatTime.formatTime(-61.)->Jest.expect->Jest.toBe("-2:-1")
  FormatTime.formatTime(Float.Constants.positiveInfinity)->Jest.expect->Jest.toBe("Infinity:NaN")
  let big = Math.pow(2., ~exp=40.) + 0.5
  let rounded = Math.round(big)
  let minutes = Math.floor(rounded / 60.)
  let seconds = Float.mod(rounded, 60.)->String.make->String.padStart(2, "0")
  FormatTime.formatTime(big)->Jest.expect->Jest.toBe(`${String.make(minutes)}:${seconds}`)
})
