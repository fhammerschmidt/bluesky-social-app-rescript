type listRecord = {uri: string, name: string}
type source = {@as("type") kind: string, list: listRecord}
type cause = {@as("type") kind: string, source: source}
type props = {control: BadgeUi.dialogControl, listBlocks: array<cause>}
let \"BlockedByListDialog": React.component<props>
