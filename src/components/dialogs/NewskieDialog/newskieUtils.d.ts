import {type I18n} from '@lingui/core'
export function getJoinMessage(props: {
  i18n: I18n
  profileName: string
  isMe: boolean
  joinedViaStarterPack: boolean
  createdAt: string
  now: number
}): string
