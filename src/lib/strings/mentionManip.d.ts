// Temporary TypeScript boundary until the remaining callers move to ReScript.
interface FoundMention {
  value: string
  index: number
}

export function getMentionAt(
  text: string,
  cursorPos: number,
): FoundMention | undefined
export function insertMentionAt(
  text: string,
  cursorPos: number,
  mention: string,
): string
