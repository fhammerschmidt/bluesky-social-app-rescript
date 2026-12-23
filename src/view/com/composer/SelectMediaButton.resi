type assetType = SelectMediaButtonUi.assetType

type selected = {
  @as("type") kind: option<assetType>,
  assets: array<SelectMediaButtonUi.asset>,
  errors: array<string>,
}

type props = {
  disabled?: bool,
  allowedAssetTypes: option<assetType>,
  selectedAssetsCount: float,
  onSelectAssets: selected => unknown,
  autoOpen?: bool,
}

let \"SelectMediaButton": props => React.element
let make: props => React.element
