import {type RichText} from '@bsky/sdk/richtext'
export function enforceLen(
  str: string,
  len: number,
  ellipsis?: boolean,
  mode?: 'end' | 'middle',
): string
export function isOverMaxGraphemeCount(props: {
  text: string | RichText
  maxCount: number
}): boolean
export function countLines(str: string | undefined): number
export function augmentSearchQuery(query: string): string
