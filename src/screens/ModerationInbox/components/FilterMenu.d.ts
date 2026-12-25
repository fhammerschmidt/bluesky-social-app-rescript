type ReportFilter = 'all' | 'pending' | 'resolved' | 'unread'
export function FilterMenu(props: {
  tab: 'reports' | 'account'
  filter: ReportFilter
  setFilter: React.Dispatch<React.SetStateAction<ReportFilter>>
}): React.ReactElement
export const make: typeof FilterMenu
