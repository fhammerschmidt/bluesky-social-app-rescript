import {type Schema} from './PersistedSchema'
export type {PersistedAccount, Schema} from './PersistedSchema'
export {defaults} from './PersistedSchema'
export function init(): Promise<void>
export function get<K extends keyof Schema>(key: K): Schema[K]
export function readLatest<K extends keyof Schema>(key: K): Schema[K]
export function write<K extends keyof Schema>(
  key: K,
  value: Schema[K],
): Promise<void>
export function onUpdate<K extends keyof Schema>(
  key: K,
  cb: (v: Schema[K]) => void,
): () => void
export function clearStorage(): Promise<void>
