import {type NonEmptyArray} from './types'

export function isNonEmpty<T>(items: T[]): items is NonEmptyArray<T>
