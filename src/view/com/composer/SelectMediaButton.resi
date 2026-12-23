type assetType = SelectMediaButtonUi.assetType

type selected = {
  @as("type") kind: option<assetType>,
  assets: array<SelectMediaButtonUi.asset>,
  errors: array<string>,
}

type props<'result> = {
  disabled?: bool,
  allowedAssetTypes: option<assetType>,
  selectedAssetsCount: float,
  onSelectAssets: selected => 'result,
  autoOpen?: bool,
}

let \"SelectMediaButton": props<'result> => React.element
let make: React.component<props<'result>>
