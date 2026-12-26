export {useRecentChats} from './RecentChatsQuery'

export declare function RecentChats(props: {
  onSelectChat: (conversation: string, position: number) => void
  layout?: 'row' | 'grid'
}): React.ReactNode
export declare const make: typeof RecentChats
