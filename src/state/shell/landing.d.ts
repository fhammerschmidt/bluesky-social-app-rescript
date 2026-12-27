import {
  type ComponentType,
  type Dispatch,
  type ReactNode,
  type SetStateAction,
} from 'react'
type StarterPackLanding = {type: 'starterpack'; uri: string; isClip?: boolean}
type GroupChatJoinRequestLanding = {
  type: 'groupchat'
  uri: string
  code: string
}
type LandingType = StarterPackLanding | GroupChatJoinRequestLanding | undefined
export const Provider: ComponentType<{children: ReactNode}>
export function useActiveLanding(): LandingType
export function useSetActiveLanding(): Dispatch<SetStateAction<LandingType>>
export function useActiveStarterPack(): StarterPackLanding | undefined
export function useSetActiveStarterPack(): (
  pack: {uri: string; isClip?: boolean} | undefined,
) => void
export function useActiveGroupChatJoinRequest():
  GroupChatJoinRequestLanding | undefined
