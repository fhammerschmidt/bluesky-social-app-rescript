import {type ReactElement} from 'react'

import {type LinkProps as BaseLinkProps} from '#/components/Link'
import type * as bsky from '#/types/bsky'
type Pack = bsky.starterPack.AnyStarterPackView
export function Default(props: {starterPack?: Pack}): ReactElement | null
export function Card(props: {starterPack: Pack}): ReactElement | null
export function useStarterPackLink(props: {view: Pack}): {
  to: string
  label: string
  precache: () => void
}
export function Link(props: {
  starterPack: Pack
  onPress?: () => void
  children: BaseLinkProps['children']
}): ReactElement | null
export function Embed(props: {starterPack: Pack}): ReactElement
