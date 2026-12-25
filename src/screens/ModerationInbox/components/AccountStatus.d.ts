export function AccountStatus(props: {
  status: 'good' | 'warning' | 'atRisk'
  enforcement?: import('./util/accountData').AccountEnforcement
  hasActiveStrikes?: boolean
  autoOpen?: boolean
  onAutoOpen?: () => void
}): React.ReactElement
export const make: typeof AccountStatus
