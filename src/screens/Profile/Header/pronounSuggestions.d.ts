export function parsePronouns(
  value: string,
  suggestions: string[],
): number[] | null
export function composePronouns(
  indexes: number[],
  suggestions: string[],
): string
export function togglePronoun(
  value: string,
  index: number,
  suggestions: string[],
): string
export function describePronounsChange(
  previous: string,
  next: string,
  suggestions: string[],
):
  | {action: 'remove'}
  | {action: 'add' | 'edit'; source: 'preset' | 'combined' | 'custom'}
  | undefined
