export function useComposerLanguage(
  primaryLanguage: string,
  replyLanguages: string[] | undefined,
): {
  currentLanguages: string[]
  replyToLanguages: string[]
  setSelectedPostLanguage: (language: string | null) => void
  onSelectLanguage: (language: string) => void
  languageNudgeAt: number
  onLanguageNudge: () => void
}
