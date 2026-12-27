import {type RefObject} from 'react'
import {type LayoutChangeEvent} from 'react-native'
import {type ScrollEvent, type SharedValue} from 'react-native-reanimated'

import {type ActiveConvoStates} from '#/state/messages/convo/convoProvider'
import {type ListMethods} from '#/view/com/util/List'
import {type RenderItem} from './groupSystemMessages'

export function useMessageListScroll(args: {
  hasScrolled: boolean
  setHasScrolled: (value: boolean) => void
  flatListRef: RefObject<ListMethods | null>
  convoState: ActiveConvoStates
  renderItems: RenderItem[]
}): {
  newMessagesPill: {show: false} | {show: true; startContentOffset: number}
  listOpacity: SharedValue<number>
  footerOpacity: SharedValue<number>
  inputHeightUI: SharedValue<number>
  inputHeightJS: number
  onInputLayout: (event: LayoutChangeEvent) => void
  pendingSendScroll: RefObject<boolean>
  onContentSizeChange: (width: number, height: number) => void
  onStartReached: () => void
  onScroll: (event: ScrollEvent) => void
  scrollToEndOnPress: () => void
}
