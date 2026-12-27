module Style = NativeStyle

type author = Presentation.author
type variant = Presentation.variant

type props = {
  visible: bool,
  variant?: variant,
  count?: float,
  authors?: array<author>,
  showArrow?: bool,
  text?: string,
  label?: string,
  style?: Style.t,
  testID?: string,
  onPress: unit => unit,
}

type content = {
  variant: variant,
  count: float,
  authors: array<author>,
  showArrow: option<bool>,
  text: option<string>,
  label: option<string>,
}

module ScalePressable = {
  type props = {
    testID: string,
    disabled: bool,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    hitSlop: NativeEvents.hitSlop,
    targetScale: float,
    onPointerEnter: unit => unit,
    onPointerLeave: unit => unit,
    children: React.element,
  }

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}

module Glass = {
  type props = {
    key?: string,
    pointerEvents: [#none],
    isInteractive: bool,
    glassEffectStyle: [#regular],
    tintColor: string,
    style: Style.t,
    fallbackStyle: Style.t,
  }

  @module("#/components/GlassView") external make: React.component<props> = "GlassView"
}

@module("#/components/GlassView") external isGlassAvailable: bool = "IS_GLASS_AVAILABLE"

module ArrowTop = {
  type props = {size: [#xs | #sm], fill: string, style: Style.t}

  @module("#/components/icons/SvgIconArrow")
  external make: React.component<props> = "ArrowTop_Stroke2_Corner0_Rounded"
}

let pillHeight = 32.
let facepilePillHeight = 40.
let avatarSize = 24.
let avatarOverlap = 7.
let faceGap = 2.
let animationDuration = 200.
let pillTravel = 56.
let noAuthors = []

let dimensions = height => Style.Object(dict{"minHeight": JsValue.toUnknown(height)})

module PillLabelText = {
  @react.component
  let make = (~children) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.z10,
        RescriptUi.textXs,
        RescriptUi.fontBold,
        Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.white(theme.palette))}),
      ])}
    >
      {children}
    </RescriptUi.Text>
  }
}

// Masks leave actual transparent gaps between overlapping avatars.
module Facepile = {
  @react.component
  let make = (~authors: array<author>) => {
    let theme = RescriptUi.useTheme()
    let instance = React.useId()->String.replaceRegExp(/[^a-zA-Z0-9]/g, "")
    let radius = avatarSize / 2.
    let step = avatarSize - avatarOverlap
    let width = avatarSize + (Int.toFloat(authors->Array.length) - 1.) * step
    <NativeSvg.GradientCanvas width height=avatarSize style={Style.Array([RescriptUi.z10])}>
      <NativeSvg.Defs>
        {authors
        ->Array.mapWithIndex((author, index) => {
          let position = Int.toFloat(index) * step + radius
          <NativeSvg.Mask
            key={author.did}
            id={`${instance}-${Int.toString(index)}`}
            maskUnits=#userSpaceOnUse
            x=0.
            y=0.
            width
            height=avatarSize
          >
            <NativeSvg.Circle cx=position cy=radius r=radius fill="white" />
            {index > 0
              ? <NativeSvg.Circle
                  cx={position - step} cy=radius r={radius + faceGap} fill="black"
                />
              : React.null}
          </NativeSvg.Mask>
        })
        ->React.array}
      </NativeSvg.Defs>
      {authors
      ->Array.mapWithIndex((author, index) => {
        let position = Int.toFloat(index) * step
        <NativeSvg.Group key={author.did} mask={`url(#${instance}-${Int.toString(index)})`}>
          <NativeSvg.Circle
            cx={position + radius}
            cy=radius
            r=radius
            fill={RescriptUi.backgroundColor(theme.atoms.bg_contrast_25)}
          />
          <NativeSvg.Image
            href=?{author.avatar}
            x=position
            y=0.
            width=avatarSize
            height=avatarSize
            preserveAspectRatio="xMidYMid slice"
          />
        </NativeSvg.Group>
      })
      ->React.array}
    </NativeSvg.GradientCanvas>
  }
}

@react.componentWithProps
let make = (
  {visible, ?variant, ?count, ?authors, ?showArrow, ?text, ?label, ?style, ?testID, onPress}: props,
) => {
  let variant = variant->Option.getOr(#newPosts)
  let count = count->Option.getOr(0.)
  let authors = authors->Option.getOr(noAuthors)
  let testID = testID->Option.getOr("newPostsPill")
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let reducedMotion = Reanimated.useReducedMotion()
  let {
    state: hovered,
    onIn: onHoverIn,
    onOut: onHoverOut,
  } = UseInteractionState.useInteractionState()

  // A glass view must be rebuilt after a genuine background return.
  let (glassGeneration, setGlassGeneration) = ReactState.useFloatUpdaterState(0.)
  let rebuildGlass = React.useEffectEvent(() => {
    if isGlassAvailable {
      setGlassGeneration(generation => generation + 1.)
    }
  })
  React.useEffect0(() => {
    let wasBackgrounded = ref(NativeApi.AppState.currentState === Nullable.make(#background))
    let subscription = NativeApi.AppState.addChangeListener(next =>
      switch next {
      | #background => wasBackgrounded := true
      | #active if wasBackgrounded.contents =>
        wasBackgrounded := false
        rebuildGlass()
      | _ => ()
      }
    )
    Some(() => NativeApi.AppState.remove(subscription))
  })
  let travel = Reanimated.useSharedValue(-pillTravel)
  React.useEffect3(() => {
    let position = visible ? 0. : -pillTravel
    Reanimated.set(
      travel,
      reducedMotion
        ? position
        : Reanimated.withTimingEasing(
            position,
            {
              duration: animationDuration,
              easing: visible
                ? Reanimated.out(Reanimated.quad)
                : Reanimated.inward(Reanimated.quad),
            },
          ),
    )
    None
  }, (visible, reducedMotion, travel))
  let slide = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([dict{"translateY": Reanimated.get(travel)}])},
  ))
  let (isMounted, setIsMounted) = ReactState.useBoolState(visible)
  React.useEffect2(() =>
    if visible {
      setIsMounted(true)
      None
    } else {
      let timeout = Timer.setTimeout(
        () => setIsMounted(false),
        reducedMotion ? 0. : animationDuration,
      )
      Some(() => Timer.clearTimeout(timeout))
    }
  , (visible, reducedMotion))

  // Exiting content stays rendered but is immediately inert.
  let contentSnapshot = (): content => {variant, count, authors, showArrow, text, label}
  let (retained, setRetained) = ReactState.useDataDispatchState(contentSnapshot())
  React.useEffect7(() => {
    if visible {
      ReactState.dispatchValue(setRetained)(contentSnapshot())
    }
    None
  }, (visible, variant, count, authors, showArrow, text, label))
  let content = visible ? contentSnapshot() : retained
  let faces =
    content.authors
    ->Array.filter(author => JsValue.isTruthy(author.avatar))
    ->Array.slice(~start=0, ~end=3)
  let presentation = Presentation.newPostsPillPresentation({
    variant: content.variant,
    count: content.count,
    faceCount: faces->Array.length,
  })
  let hasArrow = content.showArrow->Option.getOr(Presentation.newPostsPillLeadsUp(content.variant))
  let defaultLabel = switch (content.variant, content.count === 0.) {
  | (#scrollToTop, _) => translate(Lingui.msgTag`Scroll to top`)
  | (#new, _) =>
    translate(
      Lingui.msg({
        message: "Load new notifications",
        comment: "Accessible action on the notification list pill.",
      }),
    )
  | (#newPostsToFetch, _) | (#newPosts, true) => translate(Lingui.msgTag`Load new posts`)
  | (#newPosts, false) =>
    Lingui.pluralText(content.count, {one: "Load # new post", other: "Load # new posts"})
  }
  let height = presentation === Null.make(#facepile) ? facepilePillHeight : pillHeight

  if !isMounted {
    React.null
  } else {
    <Reanimated.View
      pointerEvents=#"box-none"
      style={Style.Array([RescriptUi.alignCenter, style->Option.getOr(Style.Undefined)])}
    >
      <Reanimated.View
        pointerEvents={visible ? #auto : #none}
        accessibilityElementsHidden={!visible}
        importantForAccessibility={visible ? #auto : #"no-hide-descendants"}
        style=?{Style.optionalProp(slide)}
      >
        <ScalePressable
          testID
          disabled={!visible}
          accessibilityRole=#button
          accessibilityLabel={content.label->Option.getOr(defaultLabel)}
          accessibilityHint=""
          onPress
          hitSlop=RescriptUi.hitSlop20
          targetScale=0.95
          onPointerEnter=onHoverIn
          onPointerLeave=onHoverOut
        >
          <NativeView style={Style.Array([RescriptUi.roundedFull, dimensions(height)])}>
            <Glass
              key={Float.toString(glassGeneration)}
              pointerEvents=#none
              isInteractive=true
              glassEffectStyle=#regular
              tintColor=theme.palette.primary_500
              style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.roundedFull])}
              fallbackStyle={Style.Array([
                Style.Object(RescriptUi.shadowMd(theme.atoms)),
                Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_500)}),
              ])}
            />
            <NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapXs,
                RescriptUi.pxMd,
                dimensions(height),
              ])}
            >
              <SubtleHover hover=hovered style={Style.Array([RescriptUi.roundedFull])} />
              {hasArrow
                ? <ArrowTop
                    size={presentation === Null.make(#facepile) ? #sm : #xs}
                    fill={RescriptUi.white(theme.palette)}
                    style={Style.Array([RescriptUi.z10])}
                  />
                : React.null}
              {switch presentation {
              | Null.Value(#facepile) => <Facepile authors=faces />
              | Value(#generic) =>
                <PillLabelText>
                  {switch content.text {
                  | Some(text) => React.string(text)
                  | None => Lingui.trans(Lingui.msgTag`New posts`)
                  }}
                </PillLabelText>
              | Value(#new) =>
                <PillLabelText>
                  {switch content.text {
                  | Some(text) => React.string(text)
                  | None =>
                    Lingui.trans(
                      Lingui.msg({
                        message: "New",
                        context: "new content pill",
                        comment: "A short label offering newly arrived notifications.",
                      }),
                    )
                  }}
                </PillLabelText>
              | Null => React.null
              }}
            </NativeView>
          </NativeView>
        </ScalePressable>
      </Reanimated.View>
    </Reanimated.View>
  }
}

let \"NewPostsPill" = make
