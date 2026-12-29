module Types = ActivityRowTypes
module Style = NativeStyle

module Warning = {
  @react.component
  let make = () =>
    <SavedFeedRowsUi.Admonition kind=#warning>
      {Lingui.trans(Lingui.msg({message: "This activity can’t be shown right now."}))}
    </SavedFeedRowsUi.Admonition>
}

module Card = {
  @react.component
  let make = (~row, ~layout, ~position) =>
    switch row {
    | Types.Card({content, moderation, ?groupItems, related}) =>
      <>
        <ActivityHeader row position />
        <ActivityContentHider moderation>
          <AtmosphereMetricsContext.ContentItem
            item={AtmosphereActivityMetrics.getActivityCardMetric(
              row,
              content,
              position,
              groupItems->Option.map(_ => 0),
            )}
          >
            <ActivityContentCard
              content
              recommenders=?{related
              ->Array.find(item => item.Types.collection === #"site.standard.graph.recommend")
              ->Option.map(item => (item :> Types.recommenders))}
            />
          </AtmosphereMetricsContext.ContentItem>
        </ActivityContentHider>
        {switch layout {
        | Some(layout) => <ActivityGroupList row layout position />
        | None => ReactElements.falseNode
        }}
      </>
    | Warning(_) => React.null
    }
}

@react.component
let make = (~row, ~position, ~divider=true) => {
  let theme = RescriptUi.useTheme()
  let layout = GroupLayout.getActivityGroupLayout(row)
  let isCard = switch row {
  | Types.Card(_) => true
  | Warning(_) => false
  }
  <NativeView
    testID={isCard ? "activityRow" : "activityWarningRow"}
    style={Style.Array([
      RescriptUi.pxLg,
      RescriptUi.pyMd,
      Style.Object(dict{"gap": JsValue.toUnknown(AtmosphereActivityConstants.headerGap)}),
      position === 0 ? RescriptUi.pt2xl : Style.False,
      switch layout {
      | Some(_) =>
        Style.Object(
          dict{"paddingBottom": JsValue.toUnknown(RescriptUi.paddingBottom(RescriptUi.pbMd) + 8.0)},
        )
      | None => Style.Undefined
      },
      divider
        ? Style.Array([RescriptUi.borderB, Style.Object(theme.atoms.border_contrast_low)])
        : Style.False,
    ])}
  >
    {switch row {
    | Types.Card(_) => <Card row layout position />
    | Warning(_) => <Warning />
    }}
  </NativeView>
}

let \"ActivityRow" = make
