import {type Avatar} from './index'
export function AvatarCreatorItems(props: {
  type: 'emojis' | 'colors'
  avatar: Avatar
  setAvatar: React.Dispatch<React.SetStateAction<Avatar>>
}): React.ReactNode
