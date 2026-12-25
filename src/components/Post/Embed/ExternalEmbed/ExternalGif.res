module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Image = Bindings.ExpoImage.Animated

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

type props = {link: PostEmbedUi.link, params: EmbedPlayer.params}

let \"ExternalGif" = React.component(({link, params}: props) => {
  let t = RescriptUi.useTheme()
  let externalEmbedsPrefs = ExternalMediaPrefs.useExternalEmbedsPrefs()
  let l = Lingui.useLingui().translate
  let consentDialogControl = BadgeUi.useDialogControl()
  let (isPlayerActive, setIsPlayerActive) = Bindings.ReactState.useBoolState(false)
  let (isPrefetched, setIsPrefetched) = Bindings.ReactState.useBoolState(false)
  let (isAnimating, setIsAnimating) = Bindings.ReactState.BoolUpdate.useState(true)
  let imageRef = React.useRef(Nullable.null)
  let load = React.useCallback1(() => {
    setIsPlayerActive(true)
    Bindings.ExpoImage.prefetchOne(params.playerUri)
    ->Bindings.JsPromise.thenDo(_ => setIsPrefetched(true))
    ->ignore
  }, [params.playerUri])
  let onPlayPress = React.useCallback5(event => {
    Bindings.NativeEvents.preventGestureDefault(event)
    let preference =
      externalEmbedsPrefs
      ->Nullable.toOption
      ->Option.flatMap(prefs => ExternalMediaPrefs.get(prefs, params.source))
    if Option.isNone(preference) {
      BadgeUi.openDialog(consentDialogControl)
    } else if !isPlayerActive {
      load()
    } else {
      setIsAnimating(
        Modify(
          prev => {
            if isNative {
              imageRef.current
              ->Nullable.toOption
              ->Option.forEach(
                image =>
                  prev ? Image.stopAnimating(image)->ignore : Image.startAnimating(image)->ignore,
              )
            }
            !prev
          },
        ),
      )
    }
  }, (consentDialogControl, externalEmbedsPrefs, isPlayerActive, load, params.source))
  <>
    <EmbedConsent control=consentDialogControl source=params.source onAccept=load />
    <Bindings.NativePressable.GestureButton
      style={Style.Array([
        Style.Object(dict{"height": Bindings.JsValue.toUnknown(300)}),
        RescriptUi.wFull,
        RescriptUi.overflowHidden,
        Style.Object(
          dict{
            "borderBottomLeftRadius": Bindings.JsValue.toUnknown(0),
            "borderBottomRightRadius": Bindings.JsValue.toUnknown(0),
          },
        ),
      ])}
      onPress=onPlayPress
      accessibilityRole=#button
      accessibilityHint={l(Lingui.msgTag`Plays the GIF`)}
      accessibilityLabel={l(Lingui.msgTag`Play ${Lingui.Text(link.title)}`)}
    >
      <Image
        source={{
          uri: !isPrefetched || (isWeb && !isAnimating) ? link.thumb : Some(params.playerUri),
        }}
        style={Style.Object(dict{"flex": Bindings.JsValue.toUnknown(1)})}
        ref=imageRef
        autoplay=isAnimating
        contentFit=#contain
        accessibilityIgnoresInvertColors=true
        accessibilityLabel=link.title
        accessibilityHint=link.title
        cachePolicy={isIos ? #disk : #"memory-disk"}
      />
      {!isPrefetched || !isAnimating
        ? <Fill style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter])}>
            <Fill
              style={Style.Array([
                Style.Object(
                  RescriptUi.themeName(t) == "light"
                    ? t.atoms->RescriptUi.bgContrast975
                    : t.atoms.bg,
                ),
                Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.3)}),
              ])}
            />
            {!isAnimating || !isPlayerActive
              ? <PlayButtonIcon />
              : <Bindings.NativeControls.BareActivityIndicator size=#large color="white" />}
          </Fill>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativePressable.GestureButton>
  </>
})

let make = \"ExternalGif"
