type props = {
  subject: string,
  action?: string,
  date: Date.t,
  dateEnd?: Date.t,
  dateLabel?: string,
  to: PreviewContent.linkTarget,
  unread?: bool,
}

let \"ReportRow": React.component<props>
let make: React.component<props>
