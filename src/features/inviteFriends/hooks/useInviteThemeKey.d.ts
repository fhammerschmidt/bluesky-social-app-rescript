import {type InviteThemeKey} from '../themes'
export function useInviteThemeKey(): readonly [
  InviteThemeKey,
  (key: InviteThemeKey | undefined) => void,
]
