module ScrollableInnerView: {
  let make: React.component<DialogContentTypes.innerProps>
}

module InnerView: {
  let make: React.component<DialogContentTypes.innerProps>
}

module InnerFlatListView: {
  let make: React.component<DialogContentTypes.flatProps<'a>>
}

module FlatListFooterView: {
  let make: React.component<DialogContentTypes.footerProps>
}

module HandleView: {
  let make: React.component<DialogContentTypes.handleProps>
}

module CloseView: {
  type props = {}
  let make: React.component<props>
}

let \"InnerFlatList": React.component<DialogContentTypes.flatProps<'a>>
let \"Input": React.component<TextField.inputProps>
let \"ScrollableInner": React.component<DialogContentTypes.innerProps>
let \"Inner": React.component<DialogContentTypes.innerProps>
let \"FlatListFooter": React.component<DialogContentTypes.footerProps>
let \"Handle": React.component<DialogContentTypes.handleProps>
let \"Close": React.component<CloseView.props>
