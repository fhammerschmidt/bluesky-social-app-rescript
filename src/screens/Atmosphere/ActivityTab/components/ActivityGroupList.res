module Style = NativeStyle

@react.component
let make = (~row, ~layout: GroupLayout.layout, ~position) =>
  <NativeView
    testID="activityGroupList"
    style={Style.Array([
      RescriptUi.gapSm,
      Style.Object(
        dict{
          "marginTop": JsValue.toUnknown(
            RescriptUi.gapValue(RescriptUi.gapSm) - AtmosphereActivityConstants.headerGap,
          ),
        },
      ),
    ])}
  >
    {layout.compact
    ->Array.mapWithIndex((item, index) =>
      <ActivityContentHider key=item.uri moderation=item.moderation>
        <AtmosphereMetricsContext.ContentItem
          item={AtmosphereActivityMetrics.getActivityCardMetric(
            row,
            item.content,
            position,
            Some(index + 1),
          )}
        >
          <ActivityContentCard variant=#compact content=item.content />
        </AtmosphereMetricsContext.ContentItem>
      </ActivityContentHider>
    )
    ->React.array}
    {switch layout.more {
    | Some({uris, items}) => <MoreRow row position uris items />
    | None => ReactElements.falseNode
    }}
  </NativeView>

let \"ActivityGroupList" = make
