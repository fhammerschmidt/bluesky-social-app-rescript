module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph

// FlatList receives the original native list objects and three distinct
// pointer-identity sentinels. An unboxed variant with multiple object cases
// cannot represent these without changing their runtime shapes or identity.
// Keep the widening/narrowing private to the guarded renderer.
type item
type sentinel = {@as("_reactKey") reactKey: string}
external sentinelItem: sentinel => item = "%identity"
external listItems: array<Graph.listView> => array<item> = "%identity"
external asList: item => Graph.listView = "%identity"
@val external undefinedItem: item = "undefined"
@val external nullItem: item = "null"
@get external uri: item => option<string> = "uri"
@get external reactKey: item => string = "_reactKey"

let loading = sentinelItem({reactKey: "__loading__"})
let empty = sentinelItem({reactKey: "__empty__"})
let errorItem = sentinelItem({reactKey: "__error__"})

let keyExtractor = item =>
  switch item->uri {
  | Some(uri) if Bindings.JsValue.isTruthy(uri) => uri
  | _ => item->reactKey
  }

type props = {
  filter: MyListsUi.filter,
  inline?: bool,
  style?: Style.t,
  renderItem?: (Graph.listView, int) => React.element,
  testID?: string,
}

let \"MyLists" = React.component(({filter, ?inline, ?style, ?renderItem, ?testID}: props) => {
  let inline = inline->Option.getOr(false)
  let pal = ProfileSubpageHeaderUi.usePalette("default")
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = PostUi.useModerationOpts()
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  let {data, isFetching, isFetched, isError, error, refetch} = MyListsQueries.useMyListsQuery(
    filter :> string,
  )
  let isEmpty =
    !isFetching &&
    switch data {
    | Nullable.Value(data) => data->Array.length == 0
    | _ => true
    }
  let items = React.useMemo6(() => {
    let prefix = isError && isEmpty ? [errorItem] : []
    if (!isFetched && isFetching) || !Bindings.JsValue.isTruthy(moderationOpts) {
      prefix->Array.concat([loading])
    } else if isEmpty {
      prefix->Array.concat([empty])
    } else {
      prefix->Array.concat(
        switch data {
        | Nullable.Value(data) => listItems(data)
        | Undefined => [undefinedItem]
        | Null => [nullItem]
        },
      )
    }
  }, (isError, isEmpty, isFetched, isFetching, moderationOpts, data))
  let emptyText = switch filter {
  | #curate => l(Lingui.msgTag`Lists allow you to see content from your favorite people.`)
  | #mod => l(Lingui.msgTag`Public, sharable lists of users to mute or block in bulk.`)
  | _ => l(Lingui.msgTag`You have no lists.`)
  }
  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh lists"),
    (refetch, setIsPTRing),
  )
  let renderItemInner = React.useCallback5(({Bindings.NativeControls.FlatList.item: item, index}) =>
    if item === empty {
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.pxXl,
          RescriptUi.pt3xl,
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(64),
                "height": Bindings.JsValue.toUnknown(64),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconBulletList.\"BulletList_Stroke1_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("2xl"),
              "fill": Bindings.JsValue.toUnknown(t.atoms.text_contrast_medium->RescriptUi.color),
            },
          )}
        </Bindings.NativeView>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textCenter,
            RescriptUi.flex1,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
            Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(200)}),
          ])}
        >
          {React.string(emptyText)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    } else if item === errorItem {
      <ListMembersUi.ErrorMessage
        message={ProfileListUi.cleanError(error)} onPressTryAgain={Some(onRefresh)}
      />
    } else if item === loading {
      <Bindings.NativeView style={Style.Object(dict{"padding": Bindings.JsValue.toUnknown(20)})}>
        <Bindings.NativeControls.BareActivityIndicator />
      </Bindings.NativeView>
    } else {
      // Only SDK records remain after the three sentinel identity guards.
      let list = asList(item)
      switch renderItem {
      | Some(render) if Bindings.JsValue.isTruthy(render) => render(list, index)
      | _ =>
        <Bindings.NativeView
          style={Style.Array([
            index != 0 ? RescriptUi.borderT : Style.False,
            Style.Object(t.atoms.border_contrast_low),
            RescriptUi.pxLg,
            RescriptUi.pyLg,
          ])}
        >
          <MyListsUi.ListCard view=list />
        </Bindings.NativeView>
      }
    }
  , (t, renderItem, error, onRefresh, emptyText))
  let listTestID =
    testID->Option.flatMap(id => Bindings.JsValue.isTruthy(id) ? Some(id ++ "-flatlist") : None)
  if inline {
    <Bindings.NativeView ?testID ?style>
      {items->Array.length > 0
        ? <Bindings.NativeControls.FlatList
            testID=listTestID
            data=items
            keyExtractor
            renderItem=renderItemInner
            refreshControl={<Bindings.NativeControls.RefreshControl
              refreshing=isPTRing onRefresh tintColor=pal.colors.text titleColor=pal.colors.text
            />}
            contentContainerStyle={Style.Array([MyListsUi.contentContainer])}
            removeClippedSubviews=true
          />
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  } else {
    <Bindings.NativeView ?testID ?style>
      {items->Array.length > 0
        ? <MyListsUi.List
            testID=listTestID
            data=items
            keyExtractor
            renderItem=renderItemInner
            refreshing=isPTRing
            onRefresh
            contentContainerStyle={Style.Array([MyListsUi.contentContainer])}
            removeClippedSubviews=true
            desktopFixedHeight=true
            sideBorders=false
          />
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  }
})

let make = \"MyLists"
