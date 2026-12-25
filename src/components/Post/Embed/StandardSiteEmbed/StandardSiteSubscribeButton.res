module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"

type focusProps = {
  tabIndex?: int,
  onFocus?: Bindings.NativeEvents.focusEvent => unit,
}

type props = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  style?: Style.t,
  linkProps?: focusProps,
  onEmbedInteractionCallback?: unit => unit,
}

@get external styleValue: props => Style.t = "style"

module SubscribeLink = {
  type props = {
    shouldProxy: bool,
    to: Nullable.t<string>,
    label: string,
    size: [#small],
    color: [#secondary_inverted],
    tabIndex: option<int>,
    onFocus: option<Bindings.NativeEvents.focusEvent => unit>,
    style: Style.t,
    onPress: unit => unit,
    onLongPress: option<unit => unit>,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

let publicationUrl = (view: StandardSiteEmbedView.t) =>
  switch view.source {
  | Nullable.Value(source) =>
    switch source.uri {
    | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) => uri
    | _ => ""
    }
  | _ => ""
  }

let \"SubscribeButton" = React.component((props: props) => {
  let {view, ?preview, ?linkProps, ?onEmbedInteractionCallback} = props
  let style = styleValue(props)
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let haptics = ProfileLinkDialogUi.useHaptics()
  let highlightedPublisher = Publishers.matchStandardSiteHostByPublication(view)->Null.toOption
  let cta = switch highlightedPublisher {
  | Some(highlightedPublisher) =>
    l(Lingui.msgTag`Subscribe on ${Lingui.Text(highlightedPublisher.name)}`)
  | None => l(Lingui.msgTag`View publication`)
  }
  let useCustomTheme =
    StandardSiteThemeProvider.themedColors(view)->Option.mapOr(false, ((accent, foreground)) =>
      ColorGeneration.contrastRatioOption(accent, foreground)->Option.mapOr(
        false,
        ratio => ratio >= 4.5,
      )
    )
  switch view.source {
  | Nullable.Value(source) =>
    let publicationTitle = source.title
    let label = switch highlightedPublisher {
    | Some(highlightedPublisher) =>
      Bindings.JsValue.isTruthy(publicationTitle)
        ? l(
            Lingui.msgTag`Subscribe to ${Lingui.Text(publicationTitle)} on ${Lingui.Text(
              highlightedPublisher.name,
            )}`,
          )
        : l(Lingui.msgTag`Subscribe on ${Lingui.Text(highlightedPublisher.name)}`)
    | None =>
      Bindings.JsValue.isTruthy(publicationTitle)
        ? l(Lingui.msgTag`View ${Lingui.Text(publicationTitle)}`)
        : l(Lingui.msgTag`View publication`)
    }
    let metric = (subscribe, other) =>
      PostUi.metric(
        ax,
        Option.isSome(highlightedPublisher) ? subscribe : other,
        dict{"url": Bindings.JsValue.toUnknown(publicationUrl(view))},
      )
    let onPress = () => {
      haptics.tap()
      onEmbedInteractionCallback->Option.forEach(callback => callback())
      metric("embed:standardSite:subscribe:press", "embed:standardSite:publicationCta:press")
    }
    let onLongPress = isNative
      ? Some(
          () => {
            switch view.source {
            | Nullable.Value(source) =>
              switch source.uri {
              | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) =>
                haptics.longPress()
                InviteLinkUi.shareUrl(uri)->ignore
                metric(
                  "embed:standardSite:subscribe:longPress",
                  "embed:standardSite:publicationCta:longPress",
                )
              | _ => ()
              }
            | _ => ()
            }
          },
        )
      : None
    let button =
      <SubscribeLink
        shouldProxy=true
        to=source.uri
        label
        size=#small
        color=#secondary_inverted
        tabIndex={linkProps->Option.flatMap(p => p.tabIndex)}
        onFocus={linkProps->Option.flatMap(p => p.onFocus)}
        style={Style.Array([
          style,
          RescriptUi.gapSm,
          Bindings.JsValue.isTruthy(preview)
            ? RescriptUi.pointerEventsNone
            : RescriptUi.pointerEventsAuto,
        ])}
        onPress
        onLongPress
      >
        {switch highlightedPublisher {
        | Some(highlightedPublisher) =>
          <>
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                Style.Object(dict{"gap": Bindings.JsValue.toUnknown(7)}),
              ])}
            >
              <ButtonIcon icon=highlightedPublisher.icon size=#md />
            </Bindings.NativeView>
            <ButtonText>{React.string(cta)}</ButtonText>
          </>
        | None =>
          <>
            <ButtonText>{React.string(cta)}</ButtonText>
            <ButtonIcon icon={SvgIconArrow.\"ArrowTopRight_Stroke2_Corner0_Rounded"} />
          </>
        }}
      </SubscribeLink>
    useCustomTheme ? <StandardSiteThemeProvider view>{button}</StandardSiteThemeProvider> : button
  | _ => React.null
  }
})

let make = \"SubscribeButton"
