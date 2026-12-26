export interface RepostButtonProps {
  isReposted: boolean
  repostCount?: number
  onRepost: () => void
  onQuote: () => void
  big?: boolean
  embeddingDisabled: boolean
  longPressToQuote?: boolean
}
export declare function RepostButtonMenu(
  props: RepostButtonProps,
): React.ReactNode
export declare const make: typeof RepostButtonMenu
