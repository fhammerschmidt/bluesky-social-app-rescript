import {type RepostButtonProps} from './RepostButtonMenu'
export declare function RepostButtonDialog(
  props: RepostButtonProps,
): React.ReactNode
export declare const make: typeof RepostButtonDialog
export declare function RepostButtonDialogInner(
  props: Pick<
    RepostButtonProps,
    'isReposted' | 'onRepost' | 'onQuote' | 'embeddingDisabled'
  >,
): React.ReactNode
