import {type Context as ReactContext} from 'react'

import {
  type ContextType,
  type ItemContextType,
  type MenuContextType,
} from './types'

export const Context: ReactContext<ContextType | null>
export const MenuContext: ReactContext<MenuContextType | null>
export const ItemContext: ReactContext<ItemContextType | null>
export function useContextMenuContext(): ContextType
export function useContextMenuMenuContext(): MenuContextType
export function useContextMenuItemContext(): ItemContextType
