export const sameAsSourceLanguage: string
export const emptyResult: string
export function attemptTranslation(
  input: string,
  targetLangCodeOriginal: string,
  sourceLangCodeOriginal?: string,
): Promise<{
  translatedText: string
  targetLanguage: string
  sourceLanguage: string | null
}>
