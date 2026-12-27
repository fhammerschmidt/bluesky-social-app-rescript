import {type ReactNode} from 'react'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useHiddenPosts(): string[] | undefined
export function useHiddenPostsApi(): {
  hidePost(args: {uri: string}): void
  unhidePost(args: {uri: string}): void
}
