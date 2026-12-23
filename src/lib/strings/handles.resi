let \"MAX_SERVICE_HANDLE_LENGTH": int
let makeValidHandle: string => string
let createFullHandle: (string, string) => string
let isInvalidHandle: string => bool
let sanitizeHandle: (string, option<string>, option<bool>) => string

type isValidHandle = {
  handleChars: bool,
  hyphenStartOrEnd: bool,
  frontLengthNotTooShort: bool,
  frontLengthNotTooLong: bool,
  totalLength: bool,
  overall: bool,
}

let validateServiceHandle: (string, string) => isValidHandle
