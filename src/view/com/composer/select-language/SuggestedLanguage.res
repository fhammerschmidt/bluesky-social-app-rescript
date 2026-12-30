module Style = NativeStyle
module Ui = RescriptUi

type platformOverride = {acceptanceThreshold?: float, deviceLocaleAcceptanceThreshold?: float}

type detectionConfig = {
  acceptanceThreshold: float,
  deviceLocaleAcceptanceThreshold: float,
  overrides: dict<platformOverride>,
}

let minTextLength = AppEnv.isWeb ? 20 : 10
let noiseFloor = 0.1
let isSupportedNative = NativeApi.Platform.os === #ios || NativeApi.Platform.os === #android

// MLKit is better at native language recognition; device locales are an
// independent prior. Keep the high web threshold for the lande detector.
let defaultConfig: detectionConfig = {
  acceptanceThreshold: isSupportedNative ? 0.9 : 0.97,
  deviceLocaleAcceptanceThreshold: isSupportedNative ? 0.8 : 0.97,
  overrides: dict{},
}

@module("#/locale/deviceLocales")
external deviceLanguageCodes: array<string> = "deviceLanguageCodes"

type detection = {
  certain: array<ExpoGuessLanguage.result>,
  uncertain: array<ExpoGuessLanguage.result>,
}

let guessLanguage = async (text, config: detectionConfig) => {
  let suggestions = await ExpoGuessLanguage.guessAsync(text)
  let certain = []
  let uncertain = []
  for suggestion of Array.asIterable(suggestions) {
    let isDeviceLocale = deviceLanguageCodes->Array.includes(suggestion.language)
    let override = config.overrides->Dict.get(suggestion.language)
    let threshold = if isDeviceLocale {
      override
      ->Option.flatMap(value => value.deviceLocaleAcceptanceThreshold)
      ->Option.getOr(config.deviceLocaleAcceptanceThreshold)
    } else {
      override
      ->Option.flatMap(value => value.acceptanceThreshold)
      ->Option.getOr(config.acceptanceThreshold)
    }
    if suggestion.confidence >= threshold {
      certain->Array.push(suggestion)->ignore
    } else if suggestion.confidence >= noiseFloor {
      uncertain->Array.push(suggestion)->ignore
    }
  }
  {certain, uncertain}
}

// Strip detected URLs, mentions and tags, using the original SDK methods.
// This is the actual original behavior (including stripping tags).
let sanitizeTextForDetection = text => {
  let rt = SdkRichText.makeText({text: String.trim(text)})
  rt->SdkRichText.detectFacetsWithoutResolution
  let sanitized = ref("")
  for segment of SdkRichText.segments(rt) {
    if (
      !SdkRichText.segmentIsLink(segment) &&
      !SdkRichText.segmentIsMention(segment) &&
      !SdkRichText.segmentIsTag(segment)
    ) {
      sanitized := sanitized.contents ++ SdkRichText.segmentText(segment)
    }
  }
  String.trim(sanitized.contents)
}

type analytics
type feature
type flags
type logger
@module("#/analytics") external useAnalytics: unit => analytics = "useAnalytics"
@get external features: analytics => flags = "features"
@get external feature: flags => feature = "ComposerLanguageDetectionEnable"
@send external enabled: (flags, feature) => bool = "enabled"
@get external logger: analytics => logger = "logger"
type loggedError = {safeMessage: JsPromise.reason}
@send external logError: (logger, string, loggedError) => unit = "error"

type languageMetric = {
  os: string,
  suggestedLanguage: string,
  currentTargetLanguages: array<string>,
  textLength: int,
}

type languageEvent = [
  | #"composer:language:suggestLanguage"
  | #"composer:language:acceptSuggestion"
  | #"composer:language:declineSuggestion"
  | #"composer:language:nudgeUser"
]

@send external metric: (analytics, languageEvent, languageMetric) => unit = "metric"
type replyMetric = {replyToLanguage: string, currentTargetLanguages: array<string>}
type replyEvent = [#"composer:language:replyNudgeAccept" | #"composer:language:replyNudgeDecline"]
@send external replyMetric: (analytics, replyEvent, replyMetric) => unit = "metric"

module LanguageSuggestionButton = {
  type props = {
    label: React.element,
    value: string,
    onAccept: string => unit,
    onDecline: unit => unit,
  }

  @react.componentWithProps
  let make = ({label, value, onAccept, onDecline}: props) => {
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    <NativeView style={Style.Array([Ui.pxLg, Ui.pySm])}>
      <NativeView
        style={Style.Array([
          Ui.gapMd,
          Ui.border,
          Ui.flexRow,
          Ui.alignCenter,
          Ui.roundedSm,
          Ui.pMd,
          Ui.plLg,
          Style.Object(theme.atoms.bg),
          Style.Object(theme.atoms.border_contrast_low),
        ])}
      >
        {React.jsx(SvgIconGlobe.\"Earth_Stroke2_Corner2_Rounded", dict{})}
        <NativeView style={Style.Array([Ui.flex1])}>
          <Typography
            style={Style.Array([
              Ui.leadingSnug,
              Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}),
            ])}
          >
            {label}
          </Typography>
        </NativeView>
        <Button
          size=#small
          color=#primary_subtle
          shape=#round
          onPress={_ => onAccept(value)}
          label={l(Lingui.msgTag`Accept this language suggestion`)}
        >
          <Button.Icon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} size=#sm />
        </Button>
        <Button
          size=#small
          color=#secondary
          shape=#round
          onPress={_ => onDecline()}
          label={l(Lingui.msgTag`Decline this language suggestion`)}
        >
          <Button.Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#sm />
        </Button>
      </NativeView>
    </NativeView>
  }
}

module GuessedLanguage = {
  type props = {
    language: string,
    metadata: {currentTargetLanguages: array<string>, rawText: string},
    onAccept: string => unit,
    onDecline: unit => unit,
  }

  @react.componentWithProps
  let make = ({language, metadata, onAccept: onAcceptOuter, onDecline: onDeclineOuter}: props) => {
    let ax = useAnalytics()
    let langPrefs = LanguagePreferences.useLanguagePrefs()
    let suggestedLanguageName = LocaleHelpers.codeToLanguageName(language, langPrefs.appLanguage)
    let data = () => {
      os: (NativeApi.Platform.os :> string),
      suggestedLanguage: language,
      currentTargetLanguages: metadata.currentTargetLanguages,
      textLength: String.length(sanitizeTextForDetection(metadata.rawText)),
    }
    let onAccept = () => {
      ax->metric(#"composer:language:acceptSuggestion", data())
      onAcceptOuter(language)
    }
    let onDecline = () => {
      ax->metric(#"composer:language:declineSuggestion", data())
      onDeclineOuter()
    }
    let logSuggestion = React.useEffectEvent(() =>
      ax->metric(#"composer:language:suggestLanguage", data())
    )
    React.useEffect1(() => {
      logSuggestion()
      None
    }, [language])
    <LanguageSuggestionButton
      label={<NativeControls.Text>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`Are you writing in <0>${Lingui.Text(
              suggestedLanguageName,
            )}</0>?`,
          }),
          dict{"0": <Typography style={Style.Array([Ui.fontSemiBold])} />},
        )}
      </NativeControls.Text>}
      value=language
      onAccept={_ => onAccept()}
      onDecline
    />
  }
}

module ReplyLanguageNudge = {
  type props = {
    language: string,
    metadata: {currentTargetLanguages: array<string>},
    onAccept: string => unit,
    onDecline: unit => unit,
  }

  @react.componentWithProps
  let make = ({language, metadata, onAccept: onAcceptOuter, onDecline: onDeclineOuter}: props) => {
    let ax = useAnalytics()
    let langPrefs = LanguagePreferences.useLanguagePrefs()
    let suggestedLanguageName = LocaleHelpers.codeToLanguageName(language, langPrefs.appLanguage)
    let data = () => {
      replyToLanguage: language,
      currentTargetLanguages: metadata.currentTargetLanguages,
    }
    let onAccept = () => {
      ax->replyMetric(#"composer:language:replyNudgeAccept", data())
      onAcceptOuter(language)
    }
    let onDecline = () => {
      ax->replyMetric(#"composer:language:replyNudgeDecline", data())
      onDeclineOuter()
    }
    <LanguageSuggestionButton
      label={<NativeControls.Text>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`The post you’re replying to was marked as being written in ${Lingui.Text(
              suggestedLanguageName,
            )} by its author. Would you like to reply in <0>${Lingui.Text(
              suggestedLanguageName,
            )}</0>?`,
          }),
          dict{"0": <Typography style={Style.Array([Ui.fontSemiBold])} />},
        )}
      </NativeControls.Text>}
      value=language
      onAccept={_ => onAccept()}
      onDecline
    />
  }
}

type props = {
  text: string,
  replyToLanguages: array<string>,
  currentLanguages: array<string>,
  onAcceptSuggestedLanguage: Null.t<string> => unit,
  onNudge?: unit => unit,
}

type detectionProps = {config: detectionConfig, currentLanguages: array<string>}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: option<unit => unit> => unit => unit = "useNonReactiveCallback"

@react.componentWithProps
let make = (
  {text, replyToLanguages, currentLanguages, onAcceptSuggestedLanguage, ?onNudge}: props,
) => {
  let ax = useAnalytics()
  let (hasInteracted, setHasInteracted) = ReactState.useBoolState(false)
  let (suggestion, setSuggestion) = ReactState.useOptionalDataState(None)
  let declined = React.useRef([])
  let onAccept = language => {
    onAcceptSuggestedLanguage(Null.make(language))
    setSuggestion(None)
  }
  let onDecline = language => {
    declined.current->Array.push(language)->ignore
    setSuggestion(None)
    setHasInteracted(true)
  }
  let config = React.useMemo0(() => defaultConfig)
  let detectionProps = UseNonReactiveObject.useNonReactiveObject({config, currentLanguages})
  let handleOnNudge = useNonReactiveCallback(onNudge)
  let detectLanguage = React.useMemo0(() => {
    let guarded = NativeControl.createAwaitGuard(
      async text => {
        let current = detectionProps.current.currentLanguages
        let {certain, uncertain} = await guessLanguage(text, detectionProps.current.config)
        let eligible = language =>
          !(current->Array.includes(language)) && !(declined.current->Array.includes(language))
        switch (certain, uncertain) {
        | ([{language}], []) if eligible(language) => setSuggestion(Some(language))
        | _ =>
          switch uncertain->Array.get(0) {
          | Some({language}) if eligible(language) =>
            handleOnNudge()
            ax->metric(
              #"composer:language:nudgeUser",
              {
                os: (NativeApi.Platform.os :> string),
                suggestedLanguage: language,
                currentTargetLanguages: current,
                textLength: String.length(text),
              },
            )
          | _ => ()
          }
          setSuggestion(None)
        }
      },
      () => (),
      error => ax->logger->logError("Error detecting language", {safeMessage: error}),
    )
    Debounce.unary(guarded, 500)
  })
  React.useEffect4(() => {
    if String.length(text) > 0 && !hasInteracted {
      setHasInteracted(true)
    }
    let flags = ax->features
    if flags->enabled(flags->feature) {
      let sanitized = sanitizeTextForDetection(text)
      if String.length(sanitized) < minTextLength {
        setSuggestion(None)
        None
      } else {
        detectLanguage(sanitized)->ignore
        Some(() => Debounce.cancelUnary(detectLanguage))
      }
    } else {
      Some(() => Debounce.cancelUnary(detectLanguage))
    }
  }, (text, hasInteracted, detectLanguage, ax))

  let replyLanguage =
    replyToLanguages
    ->Array.filterMap(lang =>
      if lang === "" {
        None
      } else {
        RescriptAtproto.Syntax.parseLanguageString(lang)
        ->Option.flatMap(tag => tag.language)
        ->Option.filter(language => language !== "")
      }
    )
    ->Array.get(0)
  switch (suggestion, replyLanguage, hasInteracted) {
  | (Some(language), _, _) if language !== "" && !(currentLanguages->Array.includes(language)) =>
    <GuessedLanguage
      language
      metadata={{currentTargetLanguages: currentLanguages, rawText: text}}
      onAccept
      onDecline={() => onDecline(language)}
    />
  | (None, Some(language), false) if !(currentLanguages->Array.includes(language)) =>
    <ReplyLanguageNudge
      language
      metadata={{currentTargetLanguages: currentLanguages}}
      onAccept
      onDecline={() => onDecline(language)}
    />
  | _ => React.null
  }
}

let \"SuggestedLanguage" = make
