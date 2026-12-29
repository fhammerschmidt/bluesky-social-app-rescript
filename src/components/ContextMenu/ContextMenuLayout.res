module Style = NativeStyle
module Ui = RescriptUi
module Animated = Reanimated

let marginOffset = style =>
  style
  ->MenuTypes.styleOrUndefined
  ->Ui.flattenStyleObject
  ->Ui.flattenedMarginLeft
  ->Option.getOr(0.0)

let origin = (align: ContextMenuContext.alignment) =>
  if align == #left {
    "bottom left"
  } else {
    "bottom right"
  }

let positionStyle = (
  align: ContextMenuContext.alignment,
  measurement: ContextMenuContext.measurement,
  screenWidth,
) =>
  if align == #left {
    Style.Object(dict{"left": JsValue.toUnknown(measurement.x)})
  } else {
    Style.Object(dict{"right": JsValue.toUnknown(screenWidth - measurement.x - measurement.width)})
  }

module Auxiliary = {
  @react.componentWithProps
  let make = ({?children, ?align, ?style}: ContextMenuTypes.auxiliaryProps) => {
    let align = align->Option.getOr(#left)
    let context = ContextMenuContext.useContextMenuContext()
    let {width: screenWidth} = NativeDimensions.useWindowDimensions()
    let {top: topInset} = NativeSafeArea.useInsets()
    let ensureOnScreenTranslationSV = Animated.useSharedValue(0.0)
    let {isOpen, mode, measurement, translationSV, animationSV} = context
    let clamp = Animated.clampValue
    let interpolate = Animated.interpolateValue
    let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      Style.Object(
        dict{
          "opacity": JsValue.toUnknown(clamp(animationSV->Animated.get, 0.0, 1.0)),
          "transform": JsValue.toUnknown([
            dict{
              "translateY": Math.max(
                ensureOnScreenTranslationSV->Animated.get,
                translationSV->Animated.get,
              ) *
              animationSV->Animated.get,
            },
            dict{"scale": interpolate(animationSV->Animated.get, [0.0, 1.0], [0.2, 1.0])},
          ]),
        },
      )
    })
    let xOffset = marginOffset(style)
    let menuContext: ContextMenuContext.menu = React.useMemo2(
      (): ContextMenuContext.menu => {align, xOffset},
      (align, xOffset),
    )
    let onLayout = React.useCallback5(_ =>
      switch measurement {
      | Null.Value(measurement) =>
        // The auxiliary bar has a fixed-height allowance. In auxiliary-only
        // mode it must move the entire menu itself; with a full menu, cap its
        // own transform for tall triggers (preserving the existing hover behavior).
        let minimumTranslation = -(measurement.y - (topInset + 80.0))
        switch mode {
        | #"auxiliary-only" =>
          translationSV->Animated.set(Math.max(minimumTranslation, 0.0))
          ensureOnScreenTranslationSV->Animated.set(0.0)
        | #full => ensureOnScreenTranslationSV->Animated.set(minimumTranslation)
        }
      | Null.Null => ()
      }
    , (mode, measurement, translationSV, topInset, ensureOnScreenTranslationSV))

    switch (isOpen, measurement) {
    | (true, Null.Value(measurement)) =>
      <ContextMenuPortal>
        <ContextMenuContext.Provider value={Null.make(context)}>
          <ContextMenuContext.MenuProvider value={Null.make(menuContext)}>
            <Animated.View
              onLayout
              style={Style.Array([
                Ui.absolute,
                Style.Object(
                  dict{
                    "top": JsValue.toUnknown(measurement.y),
                    "transformOrigin": JsValue.toUnknown(origin(align)),
                  },
                ),
                positionStyle(align, measurement, screenWidth),
                animatedStyle,
                Ui.z20,
                MenuTypes.styleOrUndefined(style),
              ])}
            >
              {MenuTypes.children(children)}
            </Animated.View>
          </ContextMenuContext.MenuProvider>
        </ContextMenuContext.Provider>
      </ContextMenuPortal>
    | _ => React.null
    }
  }
}

let menuWidth = 240.0
type cloneStyle = {style: Style.t}

module OuterView = {
  @react.componentWithProps
  let make = ({children, ?label, ?style, ?align}: ContextMenuTypes.outerProps) => {
    let align = align->Option.getOr(#left)
    let theme = Ui.useTheme()
    let context = ContextMenuContext.useContextMenuContext()
    let insets = NativeSafeArea.useInsets()
    let frame = NativeSafeArea.useFrame()
    let {width: screenWidth} = NativeDimensions.useWindowDimensions()
    let {animationSV, translationSV, measurement, isOpen, mode} = context
    let animatedContainerStyle = Animated.useAnimatedStyle(@directive(
      "'worklet'"
    ) () => Style.Object(
      dict{
        "transform": JsValue.toUnknown([
          dict{"translateY": translationSV->Animated.get * animationSV->Animated.get},
        ]),
      },
    ))
    let clamp = Animated.clampValue
    let interpolate = Animated.interpolateValue
    let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{
        "opacity": JsValue.toUnknown(clamp(animationSV->Animated.get, 0.0, 1.0)),
        "transform": JsValue.toUnknown([
          dict{"scale": interpolate(animationSV->Animated.get, [0.0, 1.0], [0.2, 1.0])},
        ]),
      },
    ))

    let onLayout = React.useCallback4((event: NativeEvents.layoutEvent) =>
      switch measurement {
      | Null.Value(measurement) =>
        let topInset = insets.top + 80.0
        let bottomInset = if AppEnv.isIos {
          insets.bottom + 20.0
        } else if AppEnv.isAndroid {
          insets.bottom + 12.0
        } else {
          0.0
        }
        let height = event.nativeEvent.layout.height
        let topPosition = measurement.y + measurement.height + Ui.spaceXs
        let diff = topPosition + height - (frame.height - bottomInset)
        let distanceMessageFromTop = measurement.y - topInset
        let translation = if diff > 0.0 {
          -diff
        } else if distanceMessageFromTop < 0.0 {
          -Math.max(distanceMessageFromTop, diff)
        } else {
          0.0
        }
        if translation !== 0.0 {
          translationSV->Animated.set(translation)
        }
      | Null.Null => ()
      }
    , (measurement, frame.height, insets, translationSV))

    let xOffset = marginOffset(style)
    let menuContext: ContextMenuContext.menu = React.useMemo2(
      (): ContextMenuContext.menu => {align, xOffset},
      (align, xOffset),
    )

    switch (isOpen, measurement) {
    | (true, Null.Value(measurement)) =>
      let label = label->Option.filter(label => label !== "")
      <ContextMenuPortal>
        <ContextMenuContext.Provider value={Null.make(context)}>
          <ContextMenuContext.MenuProvider value={Null.make(menuContext)}>
            <ContextMenuBackdrop animation=animationSV onPress=context.close />
            {switch mode {
            | #"auxiliary-only" => ReactElements.falseNode
            | #full =>
              // Position/measure the outer element without scaling; the inner
              // wrapper carries the scale and fade animation.
              <Animated.View
                onLayout
                style={Style.Array([
                  Ui.absolute,
                  Ui.z10,
                  Ui.mtXs,
                  Style.Object(
                    dict{
                      "width": JsValue.toUnknown(menuWidth),
                      "top": JsValue.toUnknown(measurement.y + measurement.height),
                    },
                  ),
                  positionStyle(align, measurement, screenWidth),
                  animatedContainerStyle,
                ])}
              >
                <Animated.StyledView
                  style={Style.Array([
                    Ui.roundedMd,
                    Ui.shadowMdAtom,
                    Style.Object(theme.atoms.bg_contrast_25),
                    Ui.wFull,
                    // Native uses pixel coordinates for transform origin; the
                    // named right origin doesn't work on Android.
                    Style.Object(
                      dict{
                        "transformOrigin": JsValue.toUnknown([
                          if align == #left {
                            0.0
                          } else {
                            menuWidth
                          },
                          0.0,
                          0.0,
                        ]),
                      },
                    ),
                    animatedStyle,
                    MenuTypes.styleOrUndefined(style),
                  ])}
                >
                  <NativeView style={Style.Array([Ui.flex1, Ui.roundedMd, Ui.overflowHidden])}>
                    {switch label {
                    | Some(label) =>
                      <Typography
                        numberOfLines=1.0
                        style={Style.Array([
                          Ui.plMd,
                          Ui.ptMd,
                          Ui.prLg,
                          Ui.pbMd,
                          Ui.textXs,
                          Style.Object(theme.atoms.text_contrast_medium),
                        ])}
                      >
                        {React.string(label)}
                      </Typography>
                    | None => React.null
                    }}
                    {React.array(
                      ReactElements.flattenRequiredChildren(children)->Array.mapWithIndex((
                        child,
                        index,
                      ) => {
                        let kind = ReactElements.elementType(child)
                        if (
                          React.isValidElement(child) &&
                          (kind === JsValue.toUnknown(ContextMenuItem.make) ||
                            kind === JsValue.toUnknown(ContextMenuItems.DividerView.make))
                        ) {
                          <React.Fragment key={Int.toString(index)}>
                            {React.cloneElement(
                              child,
                              {
                                style: Style.Object(
                                  dict{
                                    "borderRadius": JsValue.toUnknown(0.0),
                                    "borderWidth": JsValue.toUnknown(0.0),
                                  },
                                ),
                              },
                            )}
                          </React.Fragment>
                        } else {
                          React.null
                        }
                      }),
                    )}
                    {switch label {
                    | Some(_) => <NativeView style={Style.Array([Ui.pbMd])} />
                    | None => React.null
                    }}
                  </NativeView>
                </Animated.StyledView>
              </Animated.View>
            }}
          </ContextMenuContext.MenuProvider>
        </ContextMenuContext.Provider>
      </ContextMenuPortal>
    | _ => React.null
    }
  }
}

let \"AuxiliaryView" = Auxiliary.make
let \"Outer" = OuterView.make
