import {type MMKV} from 'react-native-mmkv'

import {type Account, type Device} from '#/storage/schema'
export * from '#/storage/schema'

/** Compatibility declaration for the original scoped JS API. */
export class Storage<Scopes extends unknown[], Schema> {
  protected sep: string
  protected store: MMKV
  constructor(options: {id: string})
  set<Key extends keyof Schema>(
    scopes: [...Scopes, Key],
    data: Schema[Key],
  ): void
  getRaw<Key extends keyof Schema>(scopes: [...Scopes, Key]): string | undefined
  get<Key extends keyof Schema>(
    scopes: [...Scopes, Key],
  ): Schema[Key] | undefined
  remove<Key extends keyof Schema>(scopes: [...Scopes, Key]): void
  removeMany<Key extends keyof Schema>(scopes: [...Scopes], keys: Key[]): void
  removeAll(): void
  addOnValueChangedListener<Key extends keyof Schema>(
    scopes: [...Scopes, Key],
    callback: () => void,
  ): ReturnType<MMKV['addOnValueChangedListener']>
}
export function useStorage<
  Scopes extends unknown[],
  Schema,
  Key extends keyof Schema,
>(
  storage: Storage<Scopes, Schema>,
  scopes: [...Scopes, Key],
): [Schema[Key] | undefined, (data: Schema[Key]) => void]
export const device: Storage<[], Device>
export const account: Storage<[string], Account>
