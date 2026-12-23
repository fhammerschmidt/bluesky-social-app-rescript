import type * as bsky from '#/types/bsky'

export type ProfileItem = {
  type: 'profile'
  key: string
  profile: bsky.profile.AnyProfileView
}

export declare function SearchablePeopleList(
  props: {
    title: string
    showRecentConvos?: boolean
    sortByMessageDeclaration?: boolean
  } & (
    | {
        renderProfileCard: (item: ProfileItem) => React.ReactNode
        onSelectChat?: undefined
      }
    | {
        onSelectChat: (
          chat: {kind: 'user'; did: string} | {kind: 'convo'; id: string},
        ) => void
        renderProfileCard?: undefined
      }
  ),
): React.JSX.Element
