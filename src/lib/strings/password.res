// A supplied hyphen requires the email code format; otherwise accept alphanumerics.
let resetCodeRegex = /^(?:[A-Z0-9]+|[A-Z0-9]{5}-[A-Z0-9]{5})$/i

@unboxed
type resetCode = Valid(string) | @as(false) Invalid

// Format ten-character email tokens at submission, without changing the input.
let checkAndFormatResetCode = code => {
  let fixed = code->String.trim->String.toUpperCase
  if !(resetCodeRegex->RegExp.test(fixed)) {
    Invalid
  } else if fixed->String.length == 10 {
    Valid(fixed->String.slice(~start=0, ~end=5) ++ "-" ++ fixed->String.slice(~start=5))
  } else {
    Valid(fixed)
  }
}
