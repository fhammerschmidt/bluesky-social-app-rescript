// Public app dialog API. Platform-specific presentation and scroll behavior
// resolves through their shared interfaces, never through an invented default.
module OuterView = DialogPresentation.OuterView
module BackdropView = DialogPresentation.BackdropView
module InnerView = DialogContent.InnerView
module InnerFlatListView = DialogContent.InnerFlatListView
module ScrollableInnerView = DialogContent.ScrollableInnerView
module FlatListFooterView = DialogContent.FlatListFooterView
module HandleView = DialogContent.HandleView
module CloseView = DialogContent.CloseView
module HeaderView = DialogShared.HeaderView
module HeaderTextView = DialogShared.HeaderTextView
let useDialogControl = DialogContext.useDialogControl
let useDialogContext = DialogContext.useDialogContext
let useAutoOpen = DialogUtils.useAutoOpen
let \"Outer" = DialogPresentation.\"Outer"
let \"Backdrop" = DialogPresentation.\"Backdrop"
let \"Inner" = DialogContent.\"Inner"
let \"ScrollableInner" = DialogContent.\"ScrollableInner"
let \"InnerFlatList" = DialogContent.\"InnerFlatList"
let \"FlatListFooter" = DialogContent.\"FlatListFooter"
let \"Handle" = DialogContent.\"Handle"
let \"Close" = DialogContent.\"Close"
let \"Input" = DialogContent.\"Input"
let \"Header" = DialogShared.\"Header"
let \"HeaderText" = DialogShared.\"HeaderText"

module InputView = {
  let make = DialogContent.\"Input"
}
