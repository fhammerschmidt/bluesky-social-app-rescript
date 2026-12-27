module Style = NativeStyle

module BackButton = {
  module Button = {
    type props = {
      label: string,
      size: [#small],
      variant: [#ghost],
      color: [#secondary],
      shape: [#round],
      onPress: NativeEvents.gestureResponderEvent => unit,
      hitSlop: NativeEvents.hitSlop,
      style: Style.t,
      children: React.element,
    }

    @module("#/components/Button") external make: React.component<props> = "Button"
  }

  @module("#/components/Layout/const")
  external alignmentOffset: float = "BUTTON_VISUAL_ALIGNMENT_OFFSET"

  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    let onPressBack = React.useCallback1(event => {
      if !NativeEvents.defaultPrevented(event) {
        if ReactNavigation.canGoBack(navigation) {
          ReactNavigation.goBack(navigation)
        } else {
          ReactNavigation.dispatch(
            navigation,
            ProfileHeaderShellUi.getHomeNavigationAction(
              ReactNavigation.getState(navigation),
              #navigate,
            ),
          )
        }
      }
    }, [navigation])
    <LayoutHeaderUi.Slot>
      <Button
        label={translate(Lingui.msgTag`Go back`)}
        size=#small
        variant=#ghost
        color=#secondary
        shape=#round
        onPress=onPressBack
        hitSlop=RescriptUi.hitSlop30
        style={Style.Array([
          Style.Object(dict{"marginLeft": JsValue.toUnknown(-alignmentOffset)}),
          RescriptUi.bgTransparent,
          Style.Undefined,
        ])}
      >
        {React.jsx(
          SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded",
          dict{"size": JsValue.toUnknown("lg"), "fill": JsValue.toUnknown("white")},
        )}
      </Button>
    </LayoutHeaderUi.Slot>
  }
}

module Placeholder = {
  @react.component
  let make = () =>
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.roundedSm,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(36),
              "height": JsValue.toUnknown(36),
              "backgroundColor": JsValue.toUnknown("white"),
              "opacity": JsValue.toUnknown(0.8),
            },
          ),
        ])}
      />
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXs,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown("white"),
                "height": JsValue.toUnknown(14),
                "width": JsValue.toUnknown(80),
                "opacity": JsValue.toUnknown(0.8),
              },
            ),
          ])}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXs,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown("white"),
                "height": JsValue.toUnknown(10),
                "width": JsValue.toUnknown(140),
                "opacity": JsValue.toUnknown(0.6),
              },
            ),
          ])}
        />
      </NativeView>
    </NativeView>
}

// Navigation still receives external route objects, including raw navigation input
// with an absent source field. The original header hides for any present value.
@get
external sourceInterstitial: VideoFeedSource.t => option<[#discover | #explore | #none]> =
  "sourceInterstitial"

module FeedHeader = {
  type phase = Hidden | Loading | Ready(FeedSourceInfo.t)

  @react.component
  let make = (~uri, ~sourceContext: VideoFeedSource.t) => {
    let {gtMobile} = RescriptUi.useBreakpoints()
    let query = FeedQueries.useFeedSourceInfoQuery({uri: uri})
    let info = query.data
    let isLoading = ReactQuery.isLoadingWithError(query)
    let error = query.error
    let phase = if sourceInterstitial(sourceContext)->Option.isSome {
      Hidden
    } else if isLoading {
      Loading
    } else {
      switch info {
      | Nullable.Value(info) if !JsValue.isTruthy(error) => Ready(info)
      | _ => Hidden
      }
    }
    switch phase {
    | Hidden => React.null
    | Loading => <Placeholder />
    | Ready(info) =>
      <NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
        ])}
      >
        {switch FeedSourceInfo.avatar(info) {
        | Nullable.Value(avatar) if avatar !== "" =>
          <UserAvatar size=36. kind=#algo avatar={Null.make(avatar)} />
        | _ => React.null
        }}
        <NativeView style={Style.Array([RescriptUi.flex1])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.fontBold,
              RescriptUi.leadingTight,
              gtMobile ? RescriptUi.textLg : Style.False,
            ])}
            numberOfLines=2.
          >
            {React.string(FeedSourceInfo.displayName(info))}
          </RescriptUi.Text>
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              Style.Object(dict{"gap": JsValue.toUnknown(6)}),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.flexShrink,
                RescriptUi.textSm,
                RescriptUi.leadingSnug,
              ])}
              numberOfLines=1.
            >
              {React.string(
                Handles.sanitizeHandle(FeedSourceInfo.creatorHandle(info), Some("@"), None),
              )}
            </RescriptUi.Text>
          </NativeView>
        </NativeView>
      </NativeView>
    }
  }
}

@react.component
let make = (~sourceContext: VideoFeedSource.t) => {
  let content = switch sourceContext {
  | Feedgen({uri}) => <FeedHeader uri sourceContext />
  | Author(_) => React.null
  }
  <LayoutHeaderUi.Outer noBottomBorder=true>
    <BackButton />
    <LayoutHeaderUi.Content align=#left>{content}</LayoutHeaderUi.Content>
  </LayoutHeaderUi.Outer>
}

let \"Header" = make
