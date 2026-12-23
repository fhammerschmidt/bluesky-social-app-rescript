export type ValuePropositionPagerProps = {
  step: 0 | 1 | 2
  setStep: (step: 0 | 1 | 2) => void
  avatarUri?: string
}
export function ValuePropositionPager(
  props: ValuePropositionPagerProps,
): React.ReactNode
