export function ReportRow(props: {
  subject: string
  action?: string
  date: Date
  dateEnd?: Date
  dateLabel?: string
  to: React.ComponentProps<typeof import('#/components/Link').Link>['to']
  unread?: boolean
}): React.ReactElement
export const make: typeof ReportRow
