// Temporary TypeScript boundary until the remaining callers move to ReScript.
export type ProfileTab =
  'posts' | 'replies' | 'media' | 'videos' | 'feeds' | 'starter-packs' | 'lists'
export function getProfileTabIndex(
  tab: string | undefined,
  indexes: Partial<Record<ProfileTab, number | null>>,
  defaultIndex: number,
): number
