module U = LanguagePickerUi
module Ui = RescriptUi
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
@val @scope("Reflect") external deleteProperty: (dict<unknown>, string) => bool = "deleteProperty"

let \"LanguageBtn" = React.component((raw: dict<unknown>) => {
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let langPrefs = U.useLanguagePrefs()
  let currentLanguages =
    raw->U.currentLanguages->Nullable.toOption->Option.getOr([langPrefs.primaryLanguage])
  let nudgeAt = raw->U.nudgeAt->Option.getOr(0.)
  // Original LanguageBtn destructures two known props and forwards the open
  // rest object. Preserve every other enumerable prop, including symbols.
  let props = dict{...raw}
  props->deleteProperty("currentLanguages")->ignore
  props->deleteProperty("nudgeAt")->ignore
  let nudgePulse = Animated.useSharedValue(0.)
  React.useEffect2(() => {
    if nudgeAt !== 0. {
      let easing = Animated.inOut(Animated.quad)
      let fadeIn = {Animated.duration: 300., easing}
      let fadeOut = {Animated.duration: 500., easing}
      nudgePulse->Animated.setValue(
        Animated.withSequence4(
          Animated.withTimingEasing(1., fadeIn),
          Animated.withTimingEasing(0., fadeOut),
          Animated.withTimingEasing(1., fadeIn),
          Animated.withTimingEasing(0., fadeOut),
        ),
      )
    }
    None
  }, (nudgeAt, nudgePulse))
  let pulseStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"opacity": V.toUnknown(nudgePulse->Animated.value)},
  ))
  let renderChildren = (interaction: Ui.interaction) => {
    let color =
      interaction.pressed || interaction.hovered ? t.palette.primary_300 : t.palette.primary_500
    <>
      <Animated.View
        pointerEvents=#none
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "top": V.toUnknown(0.),
              "right": V.toUnknown(0.),
              "bottom": V.toUnknown(0.),
              "left": V.toUnknown(0.),
              "backgroundColor": V.toUnknown(t.atoms->U.bgContrast50->Ui.backgroundColor),
            },
          ),
          pulseStyle,
        ])}
      />
      {currentLanguages->Array.length > 0
        ? <U.Text
            style={Style.Array([
              Style.Object(dict{"color": V.toUnknown(color)}),
              Ui.fontSemiBold,
              Ui.textSm,
              Ui.leadingSnug,
              Style.Object(dict{"maxWidth": V.toUnknown(100.)}),
            ])}
            numberOfLines=1.
            maxFontSizeMultiplier=1.5
          >
            {React.string(
              currentLanguages
              ->Array.map(lang => U.codeToLanguageName(lang, langPrefs.appLanguage))
              ->Array.join(", "),
            )}
          </U.Text>
        : React.jsx(
            SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
            dict{
              "size": V.toUnknown("xs"),
              "style": V.toUnknown(Style.Object(dict{"color": V.toUnknown(color)})),
            },
          )}
    </>
  }
  React.jsx(
    U.rawButton,
    dict{
      "testID": V.toUnknown("selectLangBtn"),
      "size": V.toUnknown("small"),
      "hitSlop": U.languageDropdownHitSlop,
      "label": V.toUnknown(
        l(
          Lingui.msg({
            message: "Post language selection",
            comment: "Accessibility label for button that opens dialog to choose post language settings",
          }),
        ),
      ),
      "accessibilityHint": V.toUnknown(l(Lingui.msg({message: "Opens post language settings"}))),
      "style": V.toUnknown(Style.Array([U.mrXs, Ui.overflowHidden])),
      ...props,
      "onPress": V.toUnknown((e: Ui.gestureEvent) => {
        if props->U.onPress->Nullable.toOption->Option.isSome {
          props->U.callOnPress(e)
        }
        ax->PostUi.metric(
          "composer:language:langSelectorPressed",
          dict{"wasNudged": V.toUnknown(nudgeAt > 0.)},
        )
      }),
      "children": V.toUnknown(renderChildren),
    },
  )
})

type props = {currentLanguages?: array<string>, onSelectLanguage: string => unit, nudgeAt?: float}

let \"PostLanguageSelect" = (
  {currentLanguages: ?currentLanguagesProp, onSelectLanguage, ?nudgeAt}: props,
) => {
  let l = Lingui.useLingui().translate
  let langPrefs = U.useLanguagePrefs()
  let control = BadgeUi.useDialogControl()
  let dedupedHistory =
    [...langPrefs.postLanguageHistory, langPrefs.primaryLanguage]->Set.fromArray->Set.toArray
  let currentLanguages = switch currentLanguagesProp {
  | Some(languages) if V.isTruthy(languages) => languages
  | _ => [langPrefs.primaryLanguage]
  }
  let nudgeAt = nudgeAt->Option.getOr(0.)
  let onSelectLanguages = languages => {
    let langsString = languages->Array.join(",")
    onSelectLanguage(langsString != "" ? langsString : langPrefs.primaryLanguage)
  }
  let dialog =
    <LanguageSelectDialog
      titleText={Lingui.trans(Lingui.msg({message: "Choose post languages"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Select up to 3 languages used in this post"}),
      )}
      control
      currentLanguages
      onSelectLanguages
      maxLanguages=3.
    />
  if (
    dedupedHistory->Array.length == 1 &&
      dedupedHistory->Array.getUnsafe(0) == langPrefs.primaryLanguage
  ) {
    <>
      {React.jsx(
        \"LanguageBtn",
        dict{
          "currentLanguages": V.toUnknown(currentLanguages),
          "onPress": V.toUnknown(control->U.openControl),
          "nudgeAt": V.toUnknown(nudgeAt),
        },
      )}
      {dialog}
    </>
  } else {
    <>
      <U.Menu.Root>
        <U.Menu.Trigger label={l(Lingui.msg({message: "Select post language"}))}>
          {({props}) =>
            React.jsx(
              \"LanguageBtn",
              dict{
                "currentLanguages": V.toUnknown(currentLanguages),
                "nudgeAt": V.toUnknown(nudgeAt),
                ...props,
              },
            )}
        </U.Menu.Trigger>
        <U.Menu.Outer>
          <U.Menu.Group>
            {dedupedHistory
            ->Array.map(historyItem => {
              let langCodes = historyItem->String.split(",")
              let langName =
                langCodes
                ->Array.map(code => U.codeToLanguageName(code, langPrefs.appLanguage))
                ->Array.join(" + ")
              <U.Menu.Item
                key=historyItem
                label={l(Lingui.msgTag`Select ${Lingui.Text(langName)}`)}
                onPress={() => onSelectLanguage(historyItem)}
              >
                <U.Menu.ItemText>{React.string(langName)}</U.Menu.ItemText>
                <U.Menu.ItemRadio selected={U.fromPostLanguages(currentLanguages) == historyItem} />
              </U.Menu.Item>
            })
            ->React.array}
          </U.Menu.Group>
          {React.jsx(U.Menu.divider, dict{})}
          <U.Menu.Item
            label={l(Lingui.msg({message: "More languages..."}))} onPress={control->U.openControl}
          >
            <U.Menu.ItemText>
              {Lingui.trans(Lingui.msg({message: "More languages..."}))}
            </U.Menu.ItemText>
            <U.Menu.ItemIcon icon=SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded" />
          </U.Menu.Item>
        </U.Menu.Outer>
      </U.Menu.Root>
      {dialog}
    </>
  }
}

let \"PostLanguageSelect" = React.component(\"PostLanguageSelect")
let make = \"PostLanguageSelect"
