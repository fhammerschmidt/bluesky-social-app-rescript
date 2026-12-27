export function useIntentHandler(): void
export function useComposeIntent(): (input: {
  text: string | null
  imageUrisStr: string | null
  videoUri: string | null
  atUri?: string | null
}) => void
export function useGroupChatJoinIntent(): (code: string, uri?: string) => void
