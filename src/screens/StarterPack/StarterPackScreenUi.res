type params = {name: string, rkey: string, @as("new") isNew?: bool}
type codeParams = {code: string}
type resolvedShortLink = {data: Nullable.t<params>, isLoading: bool, isError: bool}

@module("#/state/queries/resolve-short-link")
external useResolvedStarterPackShortLink: codeParams => resolvedShortLink =
  "useResolvedStarterPackShortLink"

@module("#/types/bsky") @scope("starterPack")
external isTrustedView: StarterPackQueryContext.pack => bool = "isTrustedView"

type shortLink = {url: string}

@module("#/state/queries/shorten-link")
external useShortenLink: unit => string => promise<shortLink> = "useShortenLink"

@module("#/lib/routes/links")
external makeStarterPackLink: (string, string) => string = "makeStarterPackLink"

module Screen = {
  type props = {children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Screen"
}

module Header = {
  type props = {
    starterPack: StarterPackQueryContext.pack,
    routeParams: params,
    onOpenShareDialog: unit => unit,
  }

  @module("./StarterPackHeader") external make: React.component<props> = "StarterPackHeader"
}

type pagerChild = ProfileListScreenUi.pagerChild

type pagerProps = {
  items: array<string>,
  isHeaderReady: bool,
  renderHeader: unit => React.element,
  children: array<Null.t<pagerChild => React.element>>,
}

@module("#/view/com/pager/PagerWithHeader")
external pager: React.component<pagerProps> = "PagerWithHeader"

@module("#/lib/routes/navigation")
external getHomeNavigationAction: (
  Bindings.ReactNavigation.state,
  [#replace],
) => Bindings.ReactNavigation.action = "getHomeNavigationAction"

type logError = {safeMessage: Bindings.JsPromise.reason}

@module("#/logger") @scope("logger")
external logError: (string, logError) => unit = "error"

module Button = {
  type props = {
    variant: [#solid],
    color: [#primary | #secondary],
    label: string,
    size: [#large],
    style: Bindings.NativeStyle.t,
    disabled: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#xs], color: string}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}
