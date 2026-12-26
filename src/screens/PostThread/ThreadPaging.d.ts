import {type ThreadItem} from '#/state/queries/usePostThread'

export function selectAnchor(items: ThreadItem[]): {
  anchor?: Extract<ThreadItem, {type: 'threadPost'}>
  hasParents: boolean
}
export function sliceItems(
  items: ThreadItem[],
  deferParents: boolean,
  maxParentCount: number,
  maxChildrenCount: number,
  totalParentCount: React.RefObject<number>,
  totalChildrenCount: React.RefObject<number>,
): ThreadItem[]
export function deferReplySkeletons(
  slices: ThreadItem[],
  showReplySkeletons: boolean,
): ThreadItem[]
export function isTombstoneView(slices: ThreadItem[]): boolean
export function keyExtractor(item: ThreadItem): string
