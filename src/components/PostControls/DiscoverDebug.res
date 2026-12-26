module Style = NativeStyle

type props = {feedContext: Nullable.t<string>}
@module("#/lib/constants") external discoverDebugDids: dict<bool> = "DISCOVER_DEBUG_DIDS"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
@module("#/components/Toast") external showToast: string => unit = "show"

let \"DiscoverDebug" = React.component((props: props) => {
  let feedContext = props.feedContext
  let analytics = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let isDiscoverDebugUser =
    isInternal || {
      let did = switch currentAccount {
      | Nullable.Value(account) =>
        let did = account.did
        JsValue.isTruthy(did) ? did : ""
      | _ => ""
      }
      JsValue.isTruthy(JsObject.get(JsValue.toUnknown(discoverDebugDids), did)) ||
      PostUi.enabled(
        PostUi.features(analytics),
        PostUi.debugFeedContext(PostUi.features(analytics)),
      )
    }
  let theme = RescriptUi.useTheme()
  if !isDiscoverDebugUser {
    ReactElements.FalsyChild.make(JsValue.toUnknown(isDiscoverDebugUser))
  } else {
    switch feedContext {
    | Nullable.Value(feedContext) if JsValue.isTruthy(feedContext) =>
      <NativePressable.Propagation
        accessible=false
        hitSlop=10.0
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(
            dict{
              "zIndex": JsValue.toUnknown(1000),
              "maxWidth": JsValue.toUnknown(65),
              "bottom": JsValue.toUnknown(-4),
            },
          ),
          RescriptUi.left0,
        ])}
        onPress={event => {
          NativeEvents.stopPropagation(event)
          ExpoClipboard.setStringAsync(feedContext)->ignore
          showToast(Lingui.t`Copied to clipboard`)
        }}
      >
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Object(
            dict{
              "color": JsValue.toUnknown(RescriptUi.contrast400(theme.palette)),
              "fontSize": JsValue.toUnknown(7),
            },
          )}
        >
          {React.string(feedContext)}
        </RescriptUi.Text>
      </NativePressable.Propagation>
    | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(feedContext))
    }
  }
})

let make = \"DiscoverDebug"
