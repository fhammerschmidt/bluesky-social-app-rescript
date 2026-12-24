module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module V = Bindings.JsValue

/** How long the card stays hidden after being dismissed. */
let dismissDurationMs =
  30. *. 24. *. 60. *. 60. *. 1000.

/** Width of the card. */
let \"APP_QR_CARD_WIDTH" = 200.

let cardPadding = 16.

/** Gap between the card and the viewport edges. */
let \"APP_QR_CARD_MARGIN" = 24.

let contentGap = 8.
let enterDelayMs = 250.
let qrSize = \"APP_QR_CARD_WIDTH" -. cardPadding *. 2. -. 2.
let qrPieceSize = 4.
let qrEyeModules = 7.

/** Share of the code width left empty for the logo. */
let logoWidthRatio = 0.27

type qrColors = {pieces: array<string>, outerEyes: string, innerEyes: string}

/** Always odd, so the gap is centered on the middle module. */
let getLogoModules = qrModules => 2. *. Math.round((qrModules *. logoWidthRatio -. 1.) /. 2.) +. 1.

/**
 * Preserve the original custom finder patterns and leave the logo area empty.
 * Dots inherit the gradient fill from the library's group.
 */
let renderQrPiece = (
  {x, y, pieceSize: size, bitMatrix}: Bindings.StyledQrCode.piece,
  colors: qrColors,
) => {
  let modules = Int.toFloat(bitMatrix->Array.length)
  let key = `${Float.toString(x)}_${Float.toString(y)}`
  let eyeEnd = modules -. qrEyeModules
  let inEyeX = x < qrEyeModules || x >= eyeEnd
  let inEyeY = y < qrEyeModules || y >= eyeEnd
  if inEyeX && inEyeY && !(x >= eyeEnd && y >= eyeEnd) {
    if (x != 0. && x != eyeEnd) || (y != 0. && y != eyeEnd) {
      React.null
    } else {
      <Bindings.NativeSvg.Group key>
        <Bindings.NativeSvg.Rect
          x={(x +. 0.5) *. size}
          y={(y +. 0.5) *. size}
          width={(qrEyeModules -. 1.) *. size}
          height={(qrEyeModules -. 1.) *. size}
          rx=size
          fill="none"
          stroke=colors.outerEyes
          strokeWidth=size
        />
        <Bindings.NativeSvg.Rect
          x={(x +. 2.) *. size}
          y={(y +. 2.) *. size}
          width={3. *. size}
          height={3. *. size}
          rx={size /. 2.}
          fill=colors.innerEyes
        />
      </Bindings.NativeSvg.Group>
    }
  } else {
    let logoStart = (modules -. getLogoModules(modules)) /. 2.
    let logoEnd = modules -. logoStart
    if x >= logoStart && x < logoEnd && y >= logoStart && y < logoEnd {
      React.null
    } else {
      switch bitMatrix[Float.toInt(y)]->Option.flatMap(row => row[Float.toInt(x)]) {
      | Some(1.) =>
        <Bindings.NativeSvg.Circle
          key cx={(x +. 0.5) *. size} cy={(y +. 0.5) *. size} r={size /. 2.}
        />
      | _ => React.null
      }
    }
  }
}

let contextType = (context: AppQrUrls.appQrContext) =>
  switch context {
  | Post(_) => "post"
  | Profile(_) => "profile"
  }

module Card = {
  type props = {
    context: AppQrUrls.appQrContext,
    avoidTop: float,
    aboveBottomBar: bool,
    onDismiss: unit => unit,
  }

  let make = React.component(({context, avoidTop, aboveBottomBar, onDismiss}: props) => {
    let t = RescriptUi.useTheme()
    let ax = PostUi.useAnalytics()
    let {translate: l} = Lingui.useLingui()
    let url = AppQrUrls.getAppQrUrl(context)
    let {height: windowHeight} = Bindings.NativeDimensions.useWindowDimensions()
    let {footerHeight} = AppQrCardUi.useShellLayout()
    let (bottomBarHeight, setBottomBarHeight) = Bindings.ReactState.useFloatState(0.)
    let (cardHeight, setCardHeight) = Bindings.ReactState.useFloatState(0.)
    let reducedMotion = Bindings.Reanimated.useReducedMotion()
    let (qrModules, setQrModules) = Bindings.ReactState.useFloatState(0.)
    let qrDrawnSize = qrModules *. qrPieceSize
    let logoModules = getLogoModules(qrModules)
    Bindings.Reanimated.useAnimatedReaction(
      @directive("'worklet'") () => aboveBottomBar ? footerHeight->Bindings.Reanimated.get : 0.,
      @directive("'worklet'") height =>
        Bindings.Reanimated.scheduleOnRNFloat(setBottomBarHeight, height),
    )

    let cardTop = windowHeight -. \"APP_QR_CARD_MARGIN" -. bottomBarHeight -. cardHeight
    let fits = cardHeight > 0. && cardTop >= avoidTop +. contentGap
    let onSeen = React.useEffectEvent(() =>
      PostUi.metric(ax, "appQrCard:seen", dict{"context": V.toUnknown(contextType(context))})
    )
    React.useEffect2(() => {
      if fits {
        onSeen()
      }
      None
    }, (url, fits))

    let palette = AppQrCardUi.lightPalette
    let qrColors = if t.scheme == #dark {
      {
        pieces: ["#ffffff", palette.primary_200],
        outerEyes: palette.primary_400,
        innerEyes: "#ffffff",
      }
    } else {
      {
        pieces: [palette.primary_950, palette.primary_700],
        outerEyes: palette.primary_500,
        innerEyes: palette.primary_900,
      }
    }

    <Bindings.NativeView
      onLayout={(e: Bindings.NativeEvents.sizeEvent) =>
        setCardHeight(e.nativeEvent["layout"].height)}
      style={Style.Array([
        RescriptUi.web(
          Style.Object(
            dict{
              "position": V.toUnknown("fixed"),
              "right": V.toUnknown(\"APP_QR_CARD_MARGIN"),
              "bottom": V.toUnknown(\"APP_QR_CARD_MARGIN" +. bottomBarHeight),
              "transformOrigin": V.toUnknown("bottom right"),
            },
          ),
        ),
        RescriptUi.alignCenter,
        RescriptUi.gapMd,
        RescriptUi.pLg,
        RescriptUi.roundedMd,
        RescriptUi.border,
        RescriptUi.shadowMdAtom,
        Style.Object(t.atoms.bg_contrast_25),
        Style.Object(t.atoms.border_contrast_low),
        Style.Object(dict{"width": V.toUnknown(\"APP_QR_CARD_WIDTH")}),
        // Add the CSS animation only once measured, to avoid a flash.
        fits
          ? Style.Array([
              reducedMotion ? RescriptUi.fadeIn : RescriptUi.zoomFadeIn,
              RescriptUi.web(
                Style.Object(
                  dict{
                    "animationDelay": V.toUnknown(`${Float.toString(enterDelayMs)}ms`),
                    "animationFillMode": V.toUnknown("backwards"),
                  },
                ),
              ),
            ])
          : Style.Object(dict{"opacity": V.toUnknown(0.), "pointerEvents": V.toUnknown("none")}),
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.pxMd,
          RescriptUi.textSm,
          RescriptUi.fontSemiBold,
          RescriptUi.textCenter,
        ])}
      >
        {React.string(l(Lingui.msgTag`Get the Bluesky app`))}
      </RescriptUi.Text>
      <Bindings.NativeView.AccessibleImage
        accessible=true
        accessibilityRole=#image
        accessibilityLabel={l(Lingui.msgTag`QR code linking to this page in the Bluesky app`)}
        accessibilityHint={l(
          Lingui.msgTag`Scan with your phone camera to open this page on your phone`,
        )}
        style={Style.Object(dict{"width": V.toUnknown(qrSize), "height": V.toUnknown(qrSize)})}
      >
        <Bindings.StyledQrCode.Custom
          data=url
          style={Style.Object(dict{"width": V.toUnknown(qrSize), "height": V.toUnknown(qrSize)})}
          onChangeSize=setQrModules
          viewBox={`0 0 ${Float.toString(qrDrawnSize)} ${Float.toString(qrDrawnSize)}`}
          pieceSize=qrPieceSize
          errorCorrectionLevel=#Q
          gradient={{
            kind: #linear,
            options: {colors: qrColors.pieces, start: (0., 0.), end: (1., 1.)},
          }}
          renderCustomPieceItem={piece => renderQrPiece(piece, qrColors)}
        />
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.inset0,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
          ])}
        >
          <AppQrCardUi.Logo
            allowVariants=false
            fill=qrColors.outerEyes
            width={qrModules != 0. ? logoModules /. qrModules *. qrSize -. 12. : 0.}
          />
        </Bindings.NativeView>
      </Bindings.NativeView.AccessibleImage>
      {/* Last so the close button stacks over the title. */}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(dict{"top": V.toUnknown(6.), "right": V.toUnknown(6.)}),
        ])}
      >
        <AppQrCardUi.Button
          label={l(Lingui.msgTag`Dismiss`)}
          size=#tiny
          shape=#round
          color=#secondary
          variant=#ghost
          style={Style.Object(dict{"backgroundColor": V.toUnknown("transparent")})}
          onPress=onDismiss
        >
          <LanguagePickerUi.ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
        </AppQrCardUi.Button>
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

type props = {
  routeName: string,
  routeParams?: AppQrUrls.params,
  avoidTop?: float,
  aboveBottomBar?: bool,
}

/** Logged-out desktop card linking the viewed post/profile to the app. */
let \"AppQrCard" = React.component((
  {routeName, ?routeParams, ?avoidTop, ?aboveBottomBar}: props,
) => {
  let ax = PostUi.useAnalytics()
  let {hasSession, accounts} = AppQrCardUi.useSession()
  let (dismissedAt, setDismissedAt) = AppQrCardUi.useDismissedAt(
    AppQrCardUi.device,
    ["appQrCardDismissedAt"],
  )
  if hasSession || accounts->Array.length > 0 {
    React.null
  } else {
    let recentlyDismissed = switch dismissedAt {
    | Nullable.Value(at) if at != 0. && !Float.isNaN(at) => Date.now() -. at < dismissDurationMs
    | _ => false
    }
    if recentlyDismissed {
      React.null
    } else {
      let params = switch routeParams {
      | Some(params) => Nullable.make(params)
      | None => Nullable.undefined
      }
      switch AppQrUrls.getAppQrContext(routeName, params) {
      | Null.Null => React.null
      | Value(context) =>
        let features = ax->PostUi.features
        if !(features->PostUi.enabled(features->AppQrCardUi.appQrCardEnable)) {
          React.null
        } else {
          <Card
            context
            avoidTop={avoidTop->Option.getOr(0.)}
            aboveBottomBar={aboveBottomBar->Option.getOr(false)}
            onDismiss={() => {
              PostUi.metric(
                ax,
                "appQrCard:dismiss",
                dict{"context": V.toUnknown(contextType(context))},
              )
              setDismissedAt(Date.now())
            }}
          />
        }
      }
    }
  }
})
