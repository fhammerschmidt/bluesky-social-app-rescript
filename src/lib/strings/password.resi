@unboxed
type resetCode = Valid(string) | @as(false) Invalid

let checkAndFormatResetCode: string => resetCode
