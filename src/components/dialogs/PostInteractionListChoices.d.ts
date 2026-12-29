import {type ReactElement} from 'react'
import {type useLingui} from '@lingui/react'

import {type useHaptics} from '#/lib/haptics/Haptics'
import {type app} from '#/lexicons'

export function make(props: {
  showLists: boolean
  numberOfListsSelected: number
  lists: app.bsky.graph.defs.ListView[] | undefined
  isListsPending: boolean
  isListsError: boolean
  translate: ReturnType<typeof useLingui>['_']
  haptics: ReturnType<typeof useHaptics>
  setShowLists: (updater: (current: boolean) => boolean) => void
}): ReactElement
