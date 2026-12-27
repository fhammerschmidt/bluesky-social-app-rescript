import {type ComponentType} from 'react'

import {type SessionAccount} from '#/state/session'
type ChooseAccountFormProps = {
  onSelectAccount: (account?: SessionAccount) => void
  onPressBack: () => void
}
export const ChooseAccountForm: ComponentType<ChooseAccountFormProps>
export const make: ComponentType<ChooseAccountFormProps>
