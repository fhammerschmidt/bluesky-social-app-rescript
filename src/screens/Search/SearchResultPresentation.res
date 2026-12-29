module Ui = RescriptUi
module Style = NativeStyle
let obj = fields => Style.Object(fields)
@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
@module("#/lib/strings/errors") external shouldRetryError: unknown => bool = "shouldRetryError"
@send external errorString: unknown => string = "toString"

@module("#/lib/constants") @scope(("urls", "website", "blog"))
external searchTipsUrl: string = "searchTipsAndTricks"

module Loader = {
  @react.component
  let make = () =>
    <Layout.ContentView>
      <NativeView style=Ui.pyXl>
        <NativeControls.BareActivityIndicator />
      </NativeView>
    </Layout.ContentView>
}

module EmptyState = {
  @react.component
  let make = (~messageText, ~error=?, ~children=?) => {
    let theme = Ui.useTheme()
    <Layout.ContentView>
      <NativeView style=Ui.pXl>
        <NativeView
          style={Style.Array([Style.Object(theme.atoms.bg_contrast_25), Ui.roundedSm, Ui.pLg])}
        >
          <Typography style=Ui.textMd>{messageText}</Typography>
          {switch error {
          | Some(error) if JsValue.isTruthy(error) =>
            <>
              <NativeView
                style={Style.Array([
                  obj(
                    dict{
                      "marginVertical": JsValue.toUnknown(12.),
                      "height": JsValue.toUnknown(1.),
                      "width": JsValue.toUnknown("100%"),
                      "backgroundColor": JsValue.toUnknown(Ui.color(theme.atoms.text)),
                      "opacity": JsValue.toUnknown(0.2),
                    },
                  ),
                ])}
              />
              <Typography style={Style.Object(theme.atoms.text_contrast_medium)}>
                {Lingui.trans(Lingui.msgTag`Error: ${Lingui.Text(error)}`)}
              </Typography>
            </>
          | _ => ReactElements.falseNode
          }}
          {children->Option.getOr(React.null)}
        </NativeView>
      </NativeView>
    </Layout.ContentView>
  }
}

let errorMessage = (translate, error) =>
  shouldRetryError(error) || NetworkError.isNetworkError(error)
    ? translate(
        Lingui.msgTag`We’re sorry, but your search could not be completed. Please try again in a few minutes.`,
      )
    : translate(Lingui.msgTag`We’re sorry, but your search could not be completed.`)

module NoResultsText = {
  @react.component
  let make = (~hasFilters=false, ~query) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let queryComponents = dict{
      "0": <Typography style={Style.Array([Ui.textLg, Ui.fontMedium])}>{React.null}</Typography>,
    }
    let message = switch (hasFilters, JsValue.isTruthy(query)) {
    | (true, true) =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`No results found for “<0>${Lingui.Element(
            React.string(query),
          )}</0>” with advanced search filters applied.`,
        }),
        queryComponents,
      )
    | (true, false) =>
      Lingui.trans(
        Lingui.msgTag`No results found for your query with advanced search filters applied.`,
      )
    | _ =>
      Lingui.transWithComponents(
        Lingui.msg({
          message: Lingui.macroElementTemplate`No results found for “<0>${Lingui.Element(
            React.string(query),
          )}</0>”.`,
        }),
        queryComponents,
      )
    }
    let commonStyle = Style.Array([
      Ui.mtLg,
      Ui.textMd,
      Ui.leadingSnug,
      Style.Object(theme.atoms.text_contrast_high),
    ])
    <>
      <Typography style={Style.Array([Ui.textLg, Style.Object(theme.atoms.text_contrast_high)])}>
        {message}
      </Typography>
      {React.string("\n\n")}
      <Typography style=commonStyle>
        {hasFilters
          ? Lingui.trans(Lingui.msgTag`Try a different search term or remove some filters.`)
          : Lingui.trans(Lingui.msgTag`Try a different search term.`)}
      </Typography>
      {React.string("\n\n")}
      <Typography style=commonStyle>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: "Learn more about <0>how to use advanced search</0>.",
            context: "english-only-resource",
          }),
          dict{
            "0": <Link.InlineText
              label={translate(
                Lingui.msg({
                  message: "Read about how to use advanced search filters",
                  context: "english-only-resource",
                }),
              )}
              to={Link.Path(searchTipsUrl)}
              style={Style.Array([Ui.textMd, Ui.leadingSnug])}
            >
              {React.null}
            </Link.InlineText>,
          },
        )}
      </Typography>
    </>
  }
}

module SignedOut = {
  @react.component
  let make = (
    ~theme: Ui.theme,
    ~translate,
    ~closeAll,
    ~requestSwitchToAccount: LoggedOutState.request => unit,
  ) => {
    let showSignIn = _ => {
      closeAll()
      requestSwitchToAccount({requestedAccount: "none"})
      NativeEvents.Void
    }
    let showCreateAccount = _ => {
      closeAll()
      requestSwitchToAccount({requestedAccount: "new"})
      NativeEvents.Void
    }
    <SearchError title={translate(Lingui.msgTag`Search is currently unavailable when logged out`)}>
      <Typography style={Style.Array([Ui.textMd, Ui.textCenter, Ui.leadingSnug])}>
        {Lingui.transWithComponents(
          Lingui.msg({
            message: "<0>Sign in</0><1> or </1><2>create an account</2><3> </3><4>to search for news, sports, politics, and everything else happening on Bluesky.</4>",
          }),
          dict{
            "0": <Link.InlineText
              label={translate(Lingui.msgTag`Sign in`)} to={Link.Path("#")} onPress=showSignIn
            >
              {React.null}
            </Link.InlineText>,
            "1": <Typography style={Style.Object(theme.atoms.text_contrast_medium)}>
              {React.null}
            </Typography>,
            "2": <Link.InlineText
              label={translate(Lingui.msgTag`Create an account`)}
              to={Link.Path("#")}
              onPress=showCreateAccount
            >
              {React.null}
            </Link.InlineText>,
            "3": <Typography>{React.null}</Typography>,
            "4": <Typography style={Style.Object(theme.atoms.text_contrast_medium)}>
              {React.null}
            </Typography>,
          },
        )}
      </Typography>
    </SearchError>
  }
}
