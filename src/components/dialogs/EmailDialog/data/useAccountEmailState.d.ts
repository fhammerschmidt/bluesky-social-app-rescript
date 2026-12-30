export type AccountEmailState = {
  isEmailVerified: boolean
  email2FAEnabled: boolean
}
export const accountEmailStateQueryKey: readonly ['accountEmailState']
export function useAccountEmailState(): AccountEmailState
