module Style = NativeStyle
let parseRedirectOverlayState = AgeAssuranceRedirectCore.parseState

type contextValue = {
  isOpen: bool,
  @as("open") open_: AgeAssuranceRedirectCore.state => unit,
  close: unit => unit,
}

let context = React.createContext({isOpen: false, open_: _ => (), close: () => ()})
let useRedirectOverlayContext = () => React.useContext(context)

module ContextProvider = {
  let make = React.Context.provider(context)
}

module OverlayProvider = {
  @react.component
  let make = (~children=?) => {
    let {?currentAccount} = BadgeUi.useSession()
    let incomingUrl = ExpoLinking.useLinkingUrl()->Null.toOption
    let (state, setState) = React.useState(() => {
      let? Some(incomingUrl) = incomingUrl
      if incomingUrl === "" {
        None
      } else {
        let url = ParseLinkingUrl.parseLinkingUrl(incomingUrl)
        if Url.pathname(url) !== "/intent/age-assurance" {
          None
        } else {
          let params = Url.searchParams(url)
          let parsed = parseRedirectOverlayState(
            Some({
              result: ?(Url.get(params, "result")->Null.toOption),
              actorDid: ?(Url.get(params, "actorDid")->Null.toOption),
            }),
          )
          if AppEnv.isWeb {
            BrowserNavigation.pushNullHistoryEntry("", "/")
          }
          switch (parsed, currentAccount) {
          | (Some(parsed), Some(account)) if parsed.actorDid === account.did => Some(parsed)
          | _ => None
          }
        }
      }
    })
    let open_ = React.useCallback0(value => setState(_ => Some(value)))
    let close = React.useCallback0(() => setState(_ => None))
    let value = React.useMemo3(
      () => {isOpen: Option.isSome(state), open_, close},
      (state, open_, close),
    )
    <ContextProvider value>{children->Option.getOr(React.null)}</ContextProvider>
  }
}

module Inner = {
  @react.component
  let make = () => {
    let {close} = useRedirectOverlayContext()
    let phase = AgeAssuranceRedirectCore.usePolling(None)
    <AgeAssuranceRedirectContent surface=Overlay phase onClose={() => close()} />
  }
}

// Keep dynamic window dimensions within the same render dependency boundary as the original.
@inline(never)
let renderOverlay = (~theme: RescriptUi.theme, ~gtMobile, ~translate) => {
  let overlayStyle = Style.Array([
    RescriptUi.fixed,
    RescriptUi.inset0,
    AppEnv.isIos ? Style.False : Style.Object(dict{"zIndex": JsValue.toUnknown(9999)}),
    Style.Object(theme.atoms.bg),
    gtMobile ? RescriptUi.p2xl : RescriptUi.pXl,
    RescriptUi.alignCenter,
    AgeAssuranceRedirectUi.platformStyle({
      web: Style.Object(dict{"paddingTop": JsValue.toUnknown("35vh")}),
      defaultValue: Style.Object(
        dict{"paddingTop": JsValue.toUnknown(NativeDimensions.get("window").height * 0.35)},
      ),
    }),
  ])
  <FullWindowOverlay>
    <NativeView style=overlayStyle>
      <NativeView.DialogRole
        role=#dialog
        ariaRole=#dialog
        ariaLabel={translate(Lingui.msgTag`Verifying your age assurance status`)}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.pb3xl,
            Style.Object(dict{"width": JsValue.toUnknown(300)}),
          ])}
        >
          <Inner />
        </NativeView>
      </NativeView.DialogRole>
    </NativeView>
  </FullWindowOverlay>
}

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {isOpen} = useRedirectOverlayContext()
  let {gtMobile} = RescriptUi.useBreakpoints()
  isOpen ? renderOverlay(~theme, ~gtMobile, ~translate) : React.null
}

let \"Provider" = OverlayProvider.make
let \"RedirectOverlay" = make
