open DialogContentTypes

type scrollDefaults = {
  style: Style.t,
  contentContainerStyle: Style.t,
  ref: ReactRef.callback<NativeView.scrollView>,
  showsVerticalScrollIndicator: option<bool>,
  contentInsetAdjustmentBehavior: [#automatic | #never],
  automaticallyAdjustKeyboardInsets: bool,
}

type scrollOverrides = {
  bounces: bool,
  scrollEventThrottle: float,
  onScroll: option<NativeEvents.scrollEvent => unit>,
  onScrollEndDrag: option<NativeEvents.scrollEvent => unit>,
  onMomentumScrollEnd: option<NativeEvents.scrollEvent => unit>,
  keyboardShouldPersistTaps: [#handled],
  stickyHeaderIndices: option<array<int>>,
  children: React.element,
}

type scrollProps

@val @scope("Object")
external composeScrollProps: (scrollDefaults, dict<unknown>, scrollOverrides) => scrollProps =
  "assign"

@module("react-native") external nativeScrollView: React.component<scrollProps> = "ScrollView"

module ScrollableInnerView = {
  @react.componentWithProps
  let make = (props: innerProps) => {
    let {?ref, ?children, ?contentContainerStyle, ?header, ?footer, style: ?innerStyle} = props
    let rest = JsObject.omitBabelRest(
      props,
      ["ref", "children", "contentContainerStyle", "header", "footer", "style"],
    )
    let {
      nativeSnapPoint,
      disableDrag,
      setDisableDrag,
      isHeightConstrained,
      isNativePopover,
      setContentScrollViewTag,
    } = DialogContext.useDialogContext()
    let isAtMaxSnapPoint = nativeSnapPoint === DialogTypes.Full || isNativePopover
    let insets = NativeSafeArea.useInsets()
    let (keyboardHeight, setKeyboardHeight) = ReactState.useLazyFloatState(() =>
      AppEnv.isAndroid
        ? NativeApi.Keyboard.metrics()->Option.map(m => m.height)->Option.getOr(0.0)
        : 0.0
    )
    let keyboardEventHandler = React.useCallback0((event: NativeApi.Keyboard.event) =>
      setKeyboardHeight(event.endCoordinates.height)
    )
    UseOnKeyboard.useOnKeyboard(#keyboardDidShow, keyboardEventHandler)
    UseOnKeyboard.useOnKeyboard(#keyboardDidHide, keyboardEventHandler)
    let onScroll = (event: NativeEvents.scrollEvent) => {
      if AppEnv.isAndroid {
        let y = event.nativeEvent.contentOffset.y
        if y > 0.0 && !disableDrag {
          setDisableDrag(Set(true))
        } else if y <= 1.0 && disableDrag {
          setDisableDrag(Set(false))
        }
      }
    }
    let scrollRef = React.useMemo2(() =>
      ReactRefInterop.mergeRefs([
        ref->Option.getOr(ReactRef.Undefined),
        Callback(
          node => {
            setContentScrollViewTag(SourceViewTag.getNativeViewTag(JsValue.toUnknown(node)))
            Some(() => setContentScrollViewTag(None))
          },
        ),
      ])
    , (ref, setContentScrollViewTag))
    let defaults = {
      style: Style.Array([whenStyle(isHeightConstrained, RescriptUi.flex1), style(innerStyle)]),
      contentContainerStyle: Style.Array([
        RescriptUi.pt2xl,
        RescriptUi.isLiquidGlass ? RescriptUi.px2xl : RescriptUi.pxXl,
        if AppEnv.isIos {
          RescriptUi.pb2xl
        } else if AppEnv.isAndroid {
          Style.Object(
            dict{
              "paddingBottom": JsValue.toUnknown(
                keyboardHeight + insets.bottom + RescriptUi.spaceXl,
              ),
            },
          )
        } else {
          Style.Undefined
        },
        style(contentContainerStyle),
      ]),
      ref: scrollRef,
      showsVerticalScrollIndicator: AppEnv.isAndroid ? Some(false) : None,
      contentInsetAdjustmentBehavior: isAtMaxSnapPoint ? #automatic : #never,
      automaticallyAdjustKeyboardInsets: isAtMaxSnapPoint,
    }
    let scrollHandler = AppEnv.isAndroid ? Some(onScroll) : None
    let props = composeScrollProps(
      defaults,
      rest,
      {
        bounces: isAtMaxSnapPoint,
        scrollEventThrottle: 50.0,
        onScroll: scrollHandler,
        onScrollEndDrag: scrollHandler,
        onMomentumScrollEnd: scrollHandler,
        keyboardShouldPersistTaps: #handled,
        stickyHeaderIndices: AppEnv.isIos && JsValue.isTruthy(child(header)) ? Some([0]) : None,
        children: React.array([child(header), child(children)]),
      },
    )
    <>
      {React.jsxs(nativeScrollView, props)}
      {child(footer)}
    </>
  }
}

module InnerView = ScrollableInnerView

type listDefaults = {
  keyboardShouldPersistTaps: [#handled],
  contentInsetAdjustmentBehavior: [#automatic | #never],
  automaticallyAdjustKeyboardInsets: bool,
  scrollIndicatorInsets: {top: option<float>},
  bounces: bool,
  ref: ReactRef.t<listMethods>,
  showsVerticalScrollIndicator: option<bool>,
}

type listOverrides = {style: Style.t, contentContainerStyle: Style.t}
type nativeListProps

@val @scope("Object")
external listProps: (listDefaults, dict<unknown>, listOverrides) => nativeListProps = "assign"

@module("#/view/com/util/List") external list: React.component<nativeListProps> = "List"
@inline(never) let readIsAndroid = () => AppEnv.isAndroid
@inline(never) let readIsIos = () => AppEnv.isIos

module InnerFlatListView = {
  @react.componentWithProps
  let make = (props: flatProps<'a>) => {
    let {?ref} = props
    let ref = ref->Option.getOr(ReactRef.Null)
    let {?headerOffset, ?footer, style: ?listStyle, ?contentContainerStyle} = props
    let rest = JsObject.omitBabelRest(
      props,
      ["ref", "headerOffset", "footer", "style", "contentContainerStyle"],
    )
    let insets = NativeSafeArea.useInsets()
    let {
      nativeSnapPoint,
      disableDrag,
      setDisableDrag,
      isNativePopover,
    } = DialogContext.useDialogContext()
    let isAtMaxSnapPoint = nativeSnapPoint === DialogTypes.Full || isNativePopover
    let isAndroid = readIsAndroid()
    let onScroll =
      @directive("'worklet'") (event: Reanimated.scrollEvent, _) => {
        if isAndroid {
          let y = event.contentOffset["y"]
          if y > 0.0 && !disableDrag {
            Reanimated.scheduleOnRN1(setDisableDrag, ReactState.BoolUpdate.Set(true))
          } else if y <= 1.0 && disableDrag {
            Reanimated.scheduleOnRN1(setDisableDrag, ReactState.BoolUpdate.Set(false))
          }
        }
      }
    let p = listProps(
      {
        keyboardShouldPersistTaps: #handled,
        contentInsetAdjustmentBehavior: isAtMaxSnapPoint ? #automatic : #never,
        automaticallyAdjustKeyboardInsets: isAtMaxSnapPoint,
        scrollIndicatorInsets: {top: headerOffset},
        bounces: isAtMaxSnapPoint,
        ref,
        showsVerticalScrollIndicator: AppEnv.isAndroid ? Some(false) : None,
      },
      rest,
      {
        style: Style.Array([RescriptUi.hFull, style(listStyle)]),
        contentContainerStyle: Style.Array([
          Style.Object(dict{"paddingTop": JsValue.toUnknown(headerOffset)}),
          AppEnv.isAndroid
            ? Style.Object(
                dict{
                  "paddingBottom": JsValue.toUnknown(
                    insets.top + insets.bottom + RescriptUi.spaceXl,
                  ),
                },
              )
            : Style.Undefined,
          style(contentContainerStyle),
        ]),
      },
    )
    <ScrollContext onScroll onEndDrag=onScroll onMomentumEnd=onScroll>
      {React.jsx(list, p)}
      {child(footer)}
    </ScrollContext>
  }
}

let \"InnerFlatList" = InnerFlatListView.make

module FlatListFooterView = {
  @react.componentWithProps
  let make = ({children, ?border, ?onLayout}: footerProps) => {
    let theme = RescriptUi.useTheme()
    let {bottom} = NativeSafeArea.useInsets()
    let {presentationBottomOffset} = DialogContext.useDialogContext()
    let {height} = NativeKeyboardController.useAnimation()
    let isIos = readIsIos()
    let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
      if !isIos {
        Style.Object(dict{})
      } else {
        Style.Object(
          dict{
            "transform": JsValue.toUnknown([
              {
                "translateY": Math.min(
                  0.0,
                  height->Reanimated.get + bottom + presentationBottomOffset - 10.0,
                ),
              },
            ]),
          },
        )
      }
    })
    <Reanimated.View
      ?onLayout
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.bottom0,
        RescriptUi.wFull,
        RescriptUi.z10,
        whenStyle(border->Option.getOr(true), RescriptUi.borderT),
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
        RescriptUi.pxLg,
        RescriptUi.ptMd,
        Style.Object(dict{"paddingBottom": JsValue.toUnknown(bottom + RescriptUi.spaceMd)}),
        RescriptUi.ios(animatedStyle),
      ])}
    >
      {children}
    </Reanimated.View>
  }
}

module HandleView = {
  @react.componentWithProps
  let make = ({?difference, ?fill}: handleProps) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let {screenReaderEnabled} = RescriptUi.useA11y()
    let context = DialogContext.useDialogContext()
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.wFull,
        RescriptUi.alignCenter,
        RescriptUi.z10,
        Style.Object(dict{"height": JsValue.toUnknown(20.0)}),
      ])}
    >
      <NativePressable.AccessibleAction
        accessible=screenReaderEnabled
        onPress={() => closeContext(context)}
        accessibilityLabel={translate(Lingui.msg({message: "Dismiss"}))}
        accessibilityHint={translate(Lingui.msg({message: "Double tap to close the dialog"}))}
      >
        {if !context.isNativePopover {
          <NativeView
            style={Style.Array([
              RescriptUi.roundedSm,
              Style.Object(
                dict{
                  "top": JsValue.toUnknown(RescriptUi.space2xl / 2.0 - 2.5),
                  "width": JsValue.toUnknown(35.0),
                  "height": JsValue.toUnknown(5.0),
                  "alignSelf": JsValue.toUnknown("center"),
                },
              ),
              if difference->Option.getOr(false) {
                Style.Object(
                  dict{
                    "backgroundColor": JsValue.toUnknown(RescriptUi.white(theme.palette)),
                    "opacity": JsValue.toUnknown(0.75),
                  },
                )
              } else {
                let color =
                  fill
                  ->Option.filter(s => s !== "")
                  ->Option.getOr(RescriptUi.contrast975(theme.palette))
                Style.Object(
                  dict{
                    "backgroundColor": JsValue.toUnknown(color),
                    "opacity": JsValue.toUnknown(0.5),
                  },
                )
              },
            ])}
          />
        } else {
          React.null
        }}
      </NativePressable.AccessibleAction>
    </NativeView>
  }
}

module CloseView = {
  @react.component
  let make = () => React.null
}

let \"Input" = TextField.createInput(NativeTextInput.Field.make)
let \"ScrollableInner" = ScrollableInnerView.make
let \"Inner" = InnerView.make
let \"FlatListFooter" = FlatListFooterView.make
let \"Handle" = HandleView.make
let \"Close" = CloseView.make
