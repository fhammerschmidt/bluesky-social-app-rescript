module Style = NativeStyle
type props = {error: JsPromise.reason, onRetry: unit => unit}

let \"ThreadError" = React.component(({error, onRetry}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let cleanError = UseCleanError.useCleanError()
  let (title, message) = React.useMemo3(() => {
    let title = translate(Lingui.msgTag`Error loading post`)
    let message = translate(Lingui.msgTag`Something went wrong. Please try again in a moment.`)
    let cleaned = cleanError(error)
    let raw = UseCleanError.rawText(cleaned)
    let clean = UseCleanError.cleanText(cleaned)
    if String.startsWith(JsPromise.errorMessageProperty(error), "Post not found") {
      let message = switch clean {
      | Nullable.Value(text) if JsValue.isTruthy(text) => text
      | _ =>
        switch raw {
        | Nullable.Value(text) if JsValue.isTruthy(text) => text
        | _ => message
        }
      }
      (translate(Lingui.msgTag`Post not found`), message)
    } else {
      (title, message)
    }
  }, (translate, error, cleanError))
  let outerSpace = ThreadNavigationUi.outerSpace
  <RescriptUi.LayoutCenter>
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.alignCenter,
        Style.Object(
          dict{
            "padding": JsValue.toUnknown(outerSpace),
            "paddingTop": JsValue.toUnknown(outerSpace * 2.0),
          },
        ),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.alignCenter,
          RescriptUi.gapXl,
          Style.Object(dict{"maxWidth": JsValue.toUnknown(260)}),
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.gapXs])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textCenter,
              RescriptUi.textLg,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
            ])}
          >
            {React.string(title)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textCenter,
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(message)}
          </RescriptUi.Text>
        </NativeView>
        <ThreadNavigationUi.RetryButton
          label={translate(Lingui.msgTag`Retry`)}
          size=#small
          variant=#solid
          color=#secondary_inverted
          onPress=onRetry
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</BadgeUi.ButtonText>
          <ThreadNavigationUi.RetryIcon
            icon={SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
            position=#right
          />
        </ThreadNavigationUi.RetryButton>
      </NativeView>
    </NativeView>
  </RescriptUi.LayoutCenter>
})

let make = \"ThreadError"
