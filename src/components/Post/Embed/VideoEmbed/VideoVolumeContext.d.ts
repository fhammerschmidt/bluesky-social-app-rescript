import {
  type ComponentType,
  type Dispatch,
  type ReactNode,
  type SetStateAction,
} from 'react'

export const Provider: ComponentType<{children: ReactNode}>
export function useVideoVolumeState(): readonly [
  number,
  Dispatch<SetStateAction<number>>,
]
export function useVideoMuteState(): readonly [
  boolean,
  Dispatch<SetStateAction<boolean>>,
]
