import {type RefObject} from 'react'

/** The ref itself remains stable; only its committed value changes. */
export function useNonReactiveObject<T extends Record<string, unknown>>(
  o: T,
): RefObject<T>
