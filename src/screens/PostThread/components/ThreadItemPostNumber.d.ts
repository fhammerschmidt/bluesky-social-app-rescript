import {type ComponentType} from 'react'

import {type app} from '#/lexicons'
export type ThreadItemPostNumbering = Pick<
  app.bsky.unspecced.defs.ThreadItemPost,
  'opThreadPostIndex' | 'opThreadPostCount'
>
export const POST_NUMBER_INLINE_OFFSET: number
export function useHasThreadItemPostNumber(
  value: ThreadItemPostNumbering | undefined,
): boolean
export const ThreadItemPostNumber: ComponentType<{
  value: ThreadItemPostNumbering | undefined
  inline?: boolean
}>
export const make: typeof ThreadItemPostNumber
