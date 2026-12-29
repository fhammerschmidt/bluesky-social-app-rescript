import {type View} from 'react-native'

import {
  type ThreadItem,
  type usePostThread,
} from '#/state/queries/usePostThread'
import {type OnPostSuccessData} from '#/state/shell/ShellComposerState'
import {type feedItemFromPostSource} from '#/features/feedFeedback/postSource'

export function renderItem(
  row: {item: ThreadItem; index: number},
  thread: Pick<ReturnType<typeof usePostThread>, 'state' | 'data'>,
  optimisticOnPostReply: (payload: OnPostSuccessData) => void,
  onReplyToAnchor: () => void,
  gtMobile: boolean,
  anchorFeedItem: ReturnType<typeof feedItemFromPostSource> | undefined,
  showViewCount: boolean,
  anchorRef: React.RefObject<React.ComponentRef<typeof View> | null>,
  setDeferParents: (value: boolean) => void,
): React.JSX.Element | null
