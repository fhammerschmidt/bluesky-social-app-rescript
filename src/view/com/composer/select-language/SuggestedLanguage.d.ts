export function SuggestedLanguage(props: {
  text: string
  replyToLanguages: string[]
  currentLanguages: string[]
  onAcceptSuggestedLanguage: (language: string | null) => void
  onNudge?: () => void
}): React.ReactNode
