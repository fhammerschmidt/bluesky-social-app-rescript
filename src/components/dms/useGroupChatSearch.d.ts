import {type ConvoWithDetails} from '#/components/dms/util'
export function useGroupChatSearch(props: {
  searchText: string
  enabled: boolean
  isPeopleLoading: boolean
}): {groups: ConvoWithDetails[]; isLoading: boolean}
