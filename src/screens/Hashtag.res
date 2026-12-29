module Style = NativeStyle

let atom = name => Alf.atoms->Dict.getUnsafe(name)
let renderItem = ({item}: AppList.renderInfo<RescriptAtproto.PostView.t>) => <PostCard post=item />

module Tab = {
  type props = {fullTag: string, author: option<string>, sort: SearchPostsV2.sort, active: bool}

  @react.componentWithProps
  let make = ({fullTag, author, sort, active}: props) => {
    let {translate: l} = Lingui.useLingui()
    let theme = Alf.useTheme(None)
    let {hasSession} = SessionContexts.useSession()
    let isCashtag = fullTag->String.startsWith("$")
    let queryParam = React.useMemo2(
      () => isCashtag ? "#" ++ fullTag : fullTag,
      (fullTag, isCashtag),
    )
    let filters = switch author {
    | Some(author) => dict{"author": author}
    | None => dict{}
    }
    let results = SearchPostsV2.useSearchPostsV2Query({
      query: queryParam,
      sort,
      enabled: active,
      filters,
    })
    let state = PagedSearchPostList.usePagedSearchPostList(results, #Hashtag)
    let closeAll = SettingsRootUi.useCloseAllActiveElements()
    let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
    if !hasSession {
      <SearchResultPresentation.SignedOut theme translate=l closeAll requestSwitchToAccount />
    } else {
      PagedSearchPostList.render(state, results, renderItem, () =>
        l(Lingui.msgTag`We couldn't find any results for that tag.`)
      )
    }
  }
}

type props = {route: {params: {tag: string, author?: string}}}
type section = {title: string, component: React.element}

@react.componentWithProps
let make = ({route}: props) => {
  let {tag, ?author} = route.params
  let {translate: l} = Lingui.useLingui()
  let decodedTag = React.useMemo1(() => decodeURIComponent(tag), [tag])
  let isCashtag = decodedTag->String.startsWith("$")
  let fullTag = React.useMemo2(
    () => isCashtag ? decodedTag : "#" ++ decodedTag,
    (decodedTag, isCashtag),
  )
  let headerTitle = React.useMemo2(() => {
    let displayTag = isCashtag ? fullTag->String.toUpperCase : fullTag->String.toLowerCase
    Helpers.enforceLen(Nullable.make(displayTag), 24., Some(true), Some("middle"))
  }, (fullTag, isCashtag))
  let sanitizedAuthor = React.useMemo1(() =>
    switch author {
    | Some(author) if JsValue.isTruthy(author) => Handles.sanitizeHandle(author, None, None)
    | _ => ""
    }
  , [author])
  let onShare = React.useCallback2(_ => {
    let url = Url.make("https://bsky.app")
    Url.setPathname(url, "/hashtag/" ++ decodeURIComponent(tag))
    author
    ->Option.filter(JsValue.isTruthy)
    ->Option.forEach(author => Url.set(Url.searchParams(url), "author", author))
    Sharing.shareUrl(Url.toString(url))->ignore
  }, (tag, author))
  let (activeTab, setActiveTab) = ReactState.useDataDispatchState(0)
  let setActiveTab = ReactState.dispatchValue(setActiveTab)
  let sections = React.useMemo4((): array<section> => [
    {
      title: l(Lingui.msgTag`Top`),
      component: <Tab fullTag author sort=#top active={activeTab === 0} />,
    },
    {
      title: l(Lingui.msgTag`Latest`),
      component: <Tab fullTag author sort=#latest active={activeTab === 1} />,
    },
  ], (l, fullTag, author, activeTab))
  <Layout.ScreenView>
    <Pager
      onPageSelected={index => setActiveTab(index)}
      initialPage=0
      renderTabBar={tab =>
        <Layout.CenterView
          style={Style.Array([
            atom("z_10"),
            AlfSdk.webStyle(
              Style.Array([atom("sticky"), Style.Object(dict{"top": JsValue.toUnknown(0)})]),
            ),
          ])}
        >
          <LayoutHeader.OuterView noBottomBorder=true>
            <LayoutHeader.BackButtonView />
            <LayoutHeader.ContentView>
              <LayoutHeader.TitleTextView>{React.string(headerTitle)}</LayoutHeader.TitleTextView>
              {switch author {
              | Some(author) if JsValue.isTruthy(author) =>
                <LayoutHeader.SubtitleTextView>
                  {React.string(
                    author->String.startsWith("did:")
                      ? l(Lingui.msgTag`From ${Lingui.Text(sanitizedAuthor)}`)
                      : l(Lingui.msgTag`From @${Lingui.Text(sanitizedAuthor)}`),
                  )}
                </LayoutHeader.SubtitleTextView>
              | _ => ReactElements.falseNode
              }}
            </LayoutHeader.ContentView>
            <LayoutHeader.SlotView>
              <Button
                label={l(Lingui.msgTag`Share`)}
                size=#small
                variant=#ghost
                color=#primary
                shape=#round
                onPress=onShare
                hitSlop=RescriptUi.hitSlop10Input
                style={Style.Array([Style.Object(dict{"right": JsValue.toUnknown(-3)})])}
              >
                <Button.Icon
                  icon=SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"
                  size=#md
                />
              </Button>
            </LayoutHeader.SlotView>
          </LayoutHeader.OuterView>
          {React.jsx(
            TabBar.make,
            ObjectSpread.copyUpdate(
              {
                TabBar.items: sections->Array.map(section => section.title),
                selectedPage: tab.selectedPage,
              },
              () => tab,
            ),
          )}
        </Layout.CenterView>}
    >
      {React.array(
        sections->Array.mapWithIndex((section, i) =>
          <NativeView key={Int.toString(i)}>{section.component}</NativeView>
        ),
      )}
    </Pager>
  </Layout.ScreenView>
}

let default = make
