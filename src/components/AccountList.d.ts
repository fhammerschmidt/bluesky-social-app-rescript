import {type ComponentType} from 'react'

import {type SessionAccount} from '#/state/session'
type AccountListProps = {
  onSelectAccount: (account: SessionAccount) => void
  onSelectOther: () => void
  otherLabel?: string
  pendingDid: string | null
}
export const AccountList: ComponentType<AccountListProps>
export const make: ComponentType<AccountListProps>
