import {type ComponentType, type PropsWithChildren} from 'react'

export const Provider: ComponentType<PropsWithChildren<{}>>
export function useMutedThreads(): Map<string, boolean>
export function useIsThreadMuted(uri: string, defaultValue?: boolean): boolean
export function useSetThreadMute(): (uri: string, value: boolean) => void
