let useContextMenuControl = Menu.useMenuControl

module ProviderView = ContextMenuProvider
module RootView = Menu.RootView
module TriggerView = ContextMenuTrigger
module Auxiliary = ContextMenuLayout.Auxiliary
module OuterView = ContextMenuLayout.OuterView
module ItemView = ContextMenuItem
module ItemTextView = Menu.ItemTextView
module ItemIconView = Menu.ItemIconView
module ItemRadioView = Menu.ItemRadioView
module LabelTextView = Menu.LabelTextView
module DividerView = Menu.DividerView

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
