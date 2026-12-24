module Style = Bindings.NativeStyle
module Graph = RescriptAtproto.Graph
module Client = RescriptAtproto.Client

type listItemRecord = {
  @as("$type") tag: [#"app.bsky.graph.listitem"],
  subject: string,
  list: string,
  createdAt: string,
}

type write = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
  collection: [#"app.bsky.graph.listitem"],
  rkey: string,
  value: listItemRecord,
}

type applyWritesParams = {repo: string, writes: array<write>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: Client.method<applyWritesParams, unknown> = "applyWrites"

type getListParams = {list: string, limit: int}
type getListResult = {items: array<Graph.listItemView>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getList: Client.method<getListParams, getListResult> = "getList"

@module("#/state/queries/list-members")
external getAllListMembers: (Client.t, string) => promise<array<Graph.listItemView>> =
  "getAllListMembers"

@module("#/lib/async/until")
external until: (
  int,
  float,
  Nullable.t<getListResult> => bool,
  unit => promise<getListResult>,
) => promise<bool> = "until"

type conversion = {
  skip: unit => bool,
  loadItems: unit => promise<array<Graph.listItemView>>,
  onSuccess: array<Graph.listItemView> => unit,
  errorMessage: unit => string,
  close: unit => unit,
}

@module("./starterPackListNativeAction")
external finishConversion: conversion => promise<unit> = "finishConversion"

module Outer = {
  type nativeOptions = {preventExpansion?: bool, preventDismiss?: bool}

  type props = {
    control: BadgeUi.dialogControl,
    testID?: string,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}
