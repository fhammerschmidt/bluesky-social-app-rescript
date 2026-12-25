import {type AvatarColor, type Emoji} from './OnboardingAvatarTypes'

export interface Avatar {
  image?: {
    path: string
    mime: string
    size: number
    width: number
    height: number
  }
  backgroundColor: AvatarColor
  placeholder: Emoji
  useCreatedAvatar: boolean
}

export interface AvatarContextValue {
  avatar: Avatar
  setAvatar: React.Dispatch<React.SetStateAction<Avatar>>
}

export const AvatarContext: React.Context<AvatarContextValue>
export function useAvatar(): AvatarContextValue
