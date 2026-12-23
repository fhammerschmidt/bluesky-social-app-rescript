import {type MessageDescriptor} from '@lingui/core'

import {type Props as SVGIconProps} from '#/components/icons/common'

export type GifCategory = {
  id: string
  icon: React.ComponentType<SVGIconProps>
  label: MessageDescriptor
  searchterm: string | null // null = trending/recents (handled by consumer)
}

export declare const GIF_CATEGORIES: readonly GifCategory[]

export declare function GifCategoryPills(props: {
  activeId: string
  onSelect: (category: GifCategory) => void
  hasRecents: boolean
}): React.JSX.Element
