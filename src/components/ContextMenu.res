let useContextMenuControl = DialogContext.useDialogControl

module ProviderView = ContextMenuProvider
module RootView = ContextMenuRoot
module TriggerView = ContextMenuTrigger
module Auxiliary = ContextMenuLayout.Auxiliary
module OuterView = ContextMenuLayout.OuterView
module ItemView = ContextMenuItem
module ItemTextView = ContextMenuItems.TextView
module ItemIconView = ContextMenuItems.IconView
module ItemRadioView = ContextMenuItems.RadioView
module LabelTextView = ContextMenuItems.LabelView
module DividerView = ContextMenuItems.DividerView

let \"Provider" = ProviderView.make
let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"AuxiliaryView" = Auxiliary.make
let \"Outer" = OuterView.make
let \"Item" = ItemView.make
let \"ItemText" = ItemTextView.make
let \"ItemIcon" = ItemIconView.make
let \"ItemRadio" = ItemRadioView.make
let \"LabelText" = LabelTextView.make
let \"Divider" = DividerView.make
