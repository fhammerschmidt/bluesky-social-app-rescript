type props = {
  draft: DraftTypes.summary,
  onSelect: DraftTypes.summary => unit,
  onDelete: DraftTypes.summary => unit,
}

let \"DraftItem": React.component<props>
let make: React.component<props>
