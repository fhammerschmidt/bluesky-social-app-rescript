type translate = {
  os: NativeApi.Platform.os,
  possibleSourceLanguages: option<array<string>>,
  expectedTargetLanguage: string,
  textLength: float,
  googleTranslate: bool,
}

type translateResult = {
  success: bool,
  os: NativeApi.Platform.os,
  possibleSourceLanguages: option<array<string>>,
  expectedSourceLanguage: Null.t<string>,
  expectedTargetLanguage: string,
  resultSourceLanguage: Null.t<string>,
  resultTargetLanguage: Null.t<string>,
  textLength: float,
}

type translateOverride = {
  os: NativeApi.Platform.os,
  possibleSourceLanguages: option<array<string>>,
  expectedSourceLanguage: string,
  expectedTargetLanguage: string,
  resultSourceLanguage: string,
}
