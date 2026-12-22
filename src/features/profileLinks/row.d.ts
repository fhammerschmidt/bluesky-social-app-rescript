import {type ProfileLink} from './profileLinkTypes'
export const germKey: 'germ'
export type ProfileRowItem =
  | {type: 'germ'; key: typeof germKey}
  | {type: 'link'; key: string; link: ProfileLink}
export function buildProfileRow(
  links: ProfileLink[],
  hasGerm: boolean,
): ProfileRowItem[]
export function reorderLinks(
  keys: string[],
  links: ProfileLink[],
): ProfileLink[]
