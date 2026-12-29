import {type SessionAccount} from '#/state/session'

export const DrawerContent: React.NamedExoticComponent<{}>
export const DrawerProfileCard: React.NamedExoticComponent<{
  account: SessionAccount
  onPressProfile: () => void
  onPressShare?: () => void
}>
