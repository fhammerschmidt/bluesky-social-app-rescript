module Style = NativeStyle

type props = {
  platformIds: array<ShareCatalogUi.id>,
  appTiles?: array<ShareSheetUi.appTile>,
  actions?: array<ShareSheetUi.action>,
  subject: ShareSheetUi.subject,
  onShare: unit => unit,
  onPasteHint: string => unit,
}

@get external rawTiles: props => Nullable.t<array<ShareSheetUi.appTile>> = "appTiles"
@get external rawActions: props => Nullable.t<array<ShareSheetUi.action>> = "actions"
@get external rawOnShare: props => unit => unknown = "onShare"
@get external rawOnPasteHint: props => string => unknown = "onPasteHint"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@send external closeThen: (BadgeUi.dialogControl, unit => unit) => unknown = "close"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"

let iconSize = 60.0
let actionIconSize = 25.0
let minItemWidth = 64.0
let gap = spaceSm
// A half tile at the edge reads as a swipe hint, aligned across both rows.
let columns = 4.5
// Long enough to read the paste hint before the OS opens the other app.
let pasteHintMs = 800.0

let getItemWidth = rowWidth =>
  Math.max(
    minItemWidth,
    (rowWidth - ShareSheetConstants.\"SHEET_GUTTER" - gap * Math.floor(columns)) / columns,
  )

@get external before: ShareSheetUi.appTile => Nullable.t<ShareCatalogUi.id> = "before"

let getAppTileIndex = (tile, platformIds) => {
  let before = before(tile)
  if !JsValue.isTruthy(before) {
    0
  } else {
    let order = id =>
      ShareCatalogUi.platforms->Array.findIndex(platform => platform.ShareCatalogUi.id == id)
    let index = platformIds->Array.findIndex(id => order(id) >= order(Nullable.getUnsafe(before)))
    index == -1 ? platformIds->Array.length : index
  }
}

type metricData = {
  uri: string,
  authorDid: string,
  subjectType: [#post | #profile | #feed | #list],
  platform: ShareCatalogUi.id,
  position: float,
}

type failedMetricData = {
  uri: string,
  authorDid: string,
  subjectType: [#post | #profile | #feed | #list],
  platform: ShareCatalogUi.id,
  step: Share.step,
  error: string,
  appState: Nullable.t<NativeApi.AppState.status>,
}

@send
external platformMetric: (PostUi.analytics, [#"share:press:platform"], metricData) => unknown =
  "metric"

@send
external failedMetric: (
  PostUi.analytics,
  [#"share:platform:openFailed"],
  failedMetricData,
) => unknown = "metric"

module TileRow = {
  type props = {children: React.element}

  let make = React.component(@directive("'use memo'") ({children}: props) =>
    <NativeControls.ScrollView
      horizontal=true
      style={Style.Array([RescriptUi.pt2xs])}
      contentContainerStyle={Style.Array([
        Style.Object(
          dict{
            "gap": JsValue.toUnknown(gap),
            "paddingHorizontal": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER"),
          },
        ),
      ])}
      showsHorizontalScrollIndicator=false
      alwaysBounceHorizontal=false
      nestedScrollEnabled=true
    >
      {children}
    </NativeControls.ScrollView>
  )
}

module TileLabel = {
  type props = {children: string}

  let make = React.component(@directive("'use memo'") ({children}: props) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      numberOfLines=1.0
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.textXs,
        RescriptUi.leadingSnug,
        RescriptUi.textCenter,
        Style.Object(theme.atoms.text),
      ])}
    >
      {React.string(children)}
    </RescriptUi.Text>
  })
}

module TileButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let buttonStyle = width => Style.Array([
  RescriptUi.flexCol,
  RescriptUi.gapXs,
  RescriptUi.justifyStart,
  RescriptUi.alignCenter,
  Style.Object(dict{"width": JsValue.toUnknown(width)}),
])

@get external actionLabel: ShareSheetUi.action => Nullable.t<string> = "accessibilityLabel"
@get external actionActive: ShareSheetUi.action => Nullable.t<bool> = "active"
@get external appLabel: ShareSheetUi.appTile => Nullable.t<string> = "accessibilityLabel"
@get external bgContrast50: RescriptUi.themeAtoms => Style.t = "bg_contrast_50"
@obj external iconProps: (~width: float, ~fill: string) => TEMPLATE.iconProps = ""

module ShareActionButton = {
  type props = {action: ShareSheetUi.action, width: float, onPress: unit => unit}

  let make = React.component(@directive("'use memo'") ({action, width, onPress}: props) => {
    let theme = RescriptUi.useTheme()
    let icon = action.icon
    <TileButton
      testID={"shareAction-" ++ action.id}
      label={switch actionLabel(action) {
      | Nullable.Value(label) => label
      | _ => action.label
      }}
      onPress
      style={buttonStyle(width)}
    >
      {interaction => <>
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedFull,
            JsValue.isTruthy(actionActive(action))
              ? Style.Object(
                  dict{
                    "backgroundColor": JsValue.toUnknown(
                      interaction.pressed ? theme.palette.primary_100 : theme.palette.primary_50,
                    ),
                  },
                )
              : interaction.pressed
              ? Style.Object(theme.atoms.bg_contrast_100)
              : bgContrast50(theme.atoms),
            Style.Object(
              dict{"width": JsValue.toUnknown(iconSize), "height": JsValue.toUnknown(iconSize)},
            ),
          ])}
        >
          {React.jsx(
            icon,
            iconProps(
              ~width=actionIconSize,
              ~fill=JsValue.isTruthy(actionActive(action))
                ? theme.palette.primary_500
                : RescriptUi.color(theme.atoms.text),
            ),
          )}
        </NativeView>
        <TileLabel>{action.label}</TileLabel>
      </>}
    </TileButton>
  })
}

module SharePlatformButton = {
  type props = {id: ShareCatalogUi.id, width: float, onPress: string => unit}

  let make = React.component(@directive("'use memo'") ({id, width, onPress}: props) => {
    let {translate} = Lingui.useLingui()
    let label = SharePlatformIcon.useSharePlatformLabel(id)
    <TileButton
      testID={"sharePlatform-" ++ (id :> string)}
      label={translate(Lingui.msgTag`Share to ${Lingui.Text(label)}`)}
      onPress={() => onPress(label)}
      style={buttonStyle(width)}
    >
      {interaction => <>
        <SharePlatformIcon id size=iconSize pressed=interaction.pressed />
        <TileLabel>{label}</TileLabel>
      </>}
    </TileButton>
  })
}

module ShareAppButton = {
  type props = {tile: ShareSheetUi.appTile, width: float, onPress: unit => unit}

  let make = React.component(@directive("'use memo'") ({tile, width, onPress}: props) =>
    <TileButton
      testID={"shareApp-" ++ tile.id}
      label={switch appLabel(tile) {
      | Nullable.Value(label) => label
      | _ => tile.label
      }}
      onPress
      style={buttonStyle(width)}
    >
      {interaction => <>
        <SharePlatformIcon.Brand
          appearance=tile.appearance
          gradientId={"share-app-" ++ tile.id}
          size=iconSize
          pressed=interaction.pressed
        />
        <TileLabel>{tile.label}</TileLabel>
      </>}
    </TileButton>
  )
}

type actionControl = {stayOpen?: bool, onPress: unit => unit}
@get external stayOpen: actionControl => Nullable.t<bool> = "stayOpen"
@send external pressRaw: actionControl => unknown = "onPress"

let \"ShareRow" = React.component((props: props) => {
  let platformIds = props.platformIds
  let appTiles = rawTiles(props)
  let appTiles = appTiles === Nullable.undefined ? [] : Nullable.getUnsafe(appTiles)
  let actions = rawActions(props)
  let actions = actions === Nullable.undefined ? [] : Nullable.getUnsafe(actions)
  let subject = props.subject
  let onShare = rawOnShare(props)
  let onPasteHint = rawOnPasteHint(props)
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let control = useDialogContext()
  let widthState = JsArray.babelPair(ReactState.useFloatState(minItemWidth))
  let itemWidth = JsArray.pairFirst(widthState)
  let setItemWidth = JsArray.pairSecond(widthState)
  let pasteTimeout = React.useRef(Nullable.undefined)
  // Closing by swipe/backdrop/chat cancels the queued app launch.
  React.useEffect0(() => Some(() => Timer.clearNullableTimeout(pasteTimeout.current)))
  let onPressPlatform = (id, label, position) => {
    if !JsValue.isTruthy(pasteTimeout.current) {
      platformMetric(
        analytics,
        #"share:press:platform",
        {
          uri: subject.uri,
          authorDid: subject.authorDid,
          subjectType: subject.kind,
          platform: id,
          position: Int.toFloat(position),
        },
      )->ignore
      let onOpenFailed = error => {
        failedMetric(
          analytics,
          #"share:platform:openFailed",
          {
            uri: subject.uri,
            authorDid: subject.authorDid,
            subjectType: subject.kind,
            platform: id,
            step: Share.errorStep(error),
            error: JsPromise.errorMessage(error),
            appState: switch NativeApi.AppState.currentState {
            | Nullable.Value(state) => Nullable.make(state)
            | _ => Nullable.undefined
            },
          },
        )->ignore
        RescriptUi.Toast.showRaw(
          JsValue.toUnknown(translate(Lingui.msgTag`Couldn’t open ${Lingui.Text(label)}`)),
          {kind: #error},
        )
      }
      let content: ShareCatalogUi.content = {url: subject.url, title: subject.title}
      let pasteHint = translate(Lingui.msgTag`Link copied – paste it in ${Lingui.Text(label)}`)
      let openWithPaste = () =>
        Share.openSharePlatform(id, content, Nullable.make({Share.paste: Nullable.make(true)}))
        ->JsPromise.catchRaw(onOpenFailed)
        ->ignore
      let openApp = () =>
        Share.openSharePlatform(id, content, Nullable.undefined)
        ->JsPromise.catchRaw(error => {
          if !Share.hasPasteFallback(id) {
            onOpenFailed(error)
          } else {
            RescriptUi.Toast.showRaw(JsValue.toUnknown(pasteHint), {kind: #success})
            Timer.setTimeout(openWithPaste, pasteHintMs)->ignore
          }
        })
        ->ignore
      if Share.needsPaste(id) {
        onPasteHint(pasteHint)->ignore
        pasteTimeout.current = Nullable.make(
          Timer.setTimeoutReturning(() => closeThen(control, openWithPaste), pasteHintMs),
        )
      } else {
        closeThen(control, openApp)->ignore
      }
      onShare()->ignore
    }
  }
  let onPressAction = action => {
    if JsValue.isTruthy(stayOpen(action)) {
      pressRaw(action)->ignore
    } else {
      Timer.clearNullableTimeout(pasteTimeout.current)
      closeThen(control, action.onPress)->ignore
    }
  }
  let appTilesAt = index =>
    appTiles
    ->Array.filter(tile => getAppTileIndex(tile, platformIds) == index)
    ->Array.map(tile =>
      <ShareAppButton
        key=tile.id tile width=itemWidth onPress={() => onPressAction(tile :> actionControl)}
      />
    )
  <NativeView
    style={Style.Array([
      RescriptUi.relative,
      RescriptUi.gapLg,
      RescriptUi.pbMd,
      Style.Object(
        dict{"marginHorizontal": JsValue.toUnknown(ShareSheetConstants.\"SHEET_GUTTER" * -1.0)},
      ),
    ])}
    onLayout={event => setItemWidth(getItemWidth(event.nativeEvent["layout"].width))}
  >
    {if JsArray.rawLength(appTiles) + JsArray.rawLength(platformIds) > 0.0 {
      <TileRow>
        {React.array(
          platformIds->Array.mapWithIndex((id, index) =>
            <React.Fragment key={id :> string}>
              {React.array(appTilesAt(index))}
              <SharePlatformButton
                id width=itemWidth onPress={label => onPressPlatform(id, label, index)}
              />
            </React.Fragment>
          ),
        )}
        {React.array(appTilesAt(platformIds->Array.length))}
      </TileRow>
    } else {
      ReactElements.falseNode
    }}
    <TileRow>
      {React.array(
        actions->Array.map(action =>
          <ShareActionButton
            key=action.id
            action
            width=itemWidth
            onPress={() => onPressAction(action :> actionControl)}
          />
        ),
      )}
    </TileRow>
  </NativeView>
})

let make = \"ShareRow"
