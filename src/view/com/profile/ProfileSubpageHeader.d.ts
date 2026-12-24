import {type UserAvatarType} from '#/view/com/util/UserAvatar'
import {type app} from '#/lexicons'

export declare function ProfileSubpageHeader(
  props: React.PropsWithChildren<{
    isLoading?: boolean
    href: string
    title: string | undefined
    avatar: string | undefined
    isOwner: boolean | undefined
    purpose: app.bsky.graph.defs.ListPurpose | undefined
    creator:
      | {
          did: string
          handle: string
        }
      | undefined
    avatarType: UserAvatarType | 'starter-pack'
  }>,
): React.JSX.Element
export {ProfileSubpageHeader as make}
