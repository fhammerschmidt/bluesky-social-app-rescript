export function Header(props: {
  titleText: React.ReactNode
  largeTitle?: boolean
  subtitleText?: React.ReactNode
  children?: React.ReactNode
  hasContentAbove?: boolean
}): React.ReactNode

export function SearchEmptyState(props: {query: string}): React.ReactNode
export function TotallyEmptyState(): React.ReactNode
