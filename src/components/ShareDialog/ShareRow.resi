type props = {
  platformIds: array<ShareCatalogUi.id>,
  appTiles?: array<ShareSheetUi.appTile>,
  actions?: array<ShareSheetUi.action>,
  subject: ShareSheetUi.subject,
  onShare: unit => unit,
  onPasteHint: string => unit,
}

let \"ShareRow": React.component<props>
let make: React.component<props>
