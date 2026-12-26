import {type UseMutationResult} from '@tanstack/react-query'

import {type AppNux, type Nux} from './definitions'
export {Nux} from './definitions'
export const saveNuxMutationKey: readonly ['saveNux']
export function useNuxs():
  | {nuxs: AppNux[]; status: 'ready'}
  | {nuxs: undefined; status: 'loading' | 'error'}
export function useNux<T extends Nux>(
  id: T,
):
  | {nux: Extract<AppNux, {id: T}> | undefined; status: 'ready'}
  | {nux: undefined; status: 'loading' | 'error'}
export function useSaveNux(): UseMutationResult<void, Error, AppNux, unknown>
export function useResetNuxs(): UseMutationResult<
  void,
  Error,
  string[],
  unknown
>
