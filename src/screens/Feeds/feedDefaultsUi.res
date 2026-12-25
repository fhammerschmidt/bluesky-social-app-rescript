module Style = Bindings.NativeStyle

type template = {@as("type") kind: [#feed | #list | #timeline], value: string, pinned: bool}
@module("#/lib/constants") external timeline: template = "TIMELINE_SAVED_FEED"
@module("#/lib/constants") external discover: template = "DISCOVER_SAVED_FEED"
@module("#/lib/constants") external recommended: array<template> = "RECOMMENDED_SAVED_FEEDS"

@get
external savedFeeds: ProfileListScreenUi.preferences => array<RescriptAtproto.SavedFeed.t> =
  "savedFeeds"

type mutation<'a> = {mutateAsync: 'a => promise<unit>, isPending: bool}
@get external overwriteAsync: mutation<'a> => 'a => promise<unit> = "mutateAsync"
@get external overwritePending: mutation<'a> => bool = "isPending"

@module("#/state/queries/preferences")
external useAdd: unit => mutation<array<template>> = "useAddSavedFeedsMutation"

@module("#/state/queries/preferences")
external useOverwrite: unit => mutation<array<RescriptAtproto.SavedFeed.t>> =
  "useOverwriteSavedFeedsMutation"

module SavedRecord: {
  let pin: template => template
  let withId: template => RescriptAtproto.SavedFeed.t
  let pinWithId: template => RescriptAtproto.SavedFeed.t
  let withNextId: template => RescriptAtproto.SavedFeed.t
} = {
  // The actual SDK feed records can retain additional own fields.
  external fields: template => dict<unknown> = "%identity"
  external asTemplate: dict<unknown> => template = "%identity"
  external asSaved: dict<unknown> => RescriptAtproto.SavedFeed.t = "%identity"
  let pin = base => asTemplate(dict{...fields(base), "pinned": Bindings.JsValue.toUnknown(true)})

  let withId = base =>
    asSaved(
      dict{...fields(base), "id": Bindings.JsValue.toUnknown(RescriptAtproto.Tid.nextString())},
    )

  let withNextId = base =>
    asSaved(
      dict{
        ...fields(base),
        "id": Bindings.JsValue.toUnknown(RescriptAtproto.Tid.next()->RescriptAtproto.Tid.toString),
      },
    )

  let pinWithId = base =>
    asSaved(
      dict{
        ...fields(base),
        "pinned": Bindings.JsValue.toUnknown(true),
        "id": Bindings.JsValue.toUnknown(RescriptAtproto.Tid.nextString()),
      },
    )
}

module InlineLinkText = {
  type props = {
    to: string,
    label: string,
    onPress: Bindings.NativeEvents.gestureResponderEvent => bool,
    style: Style.t,
    children?: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Button = {
  type props = {
    disabled: bool,
    label: string,
    size: [#small | #large],
    color: [#primary | #primary_subtle],
    variant?: [#solid],
    onPress: unit => promise<unit>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Link = {
  type props = {
    label: string,
    to: string,
    size: [#large],
    variant: [#solid],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

@module("#/components/hooks/useHeaderOffset")
external useHeaderOffset: unit => float = "useHeaderOffset"

@module("#/alf") @scope(("atoms", "py_3xl")) external py3xlPaddingTop: float = "paddingTop"
