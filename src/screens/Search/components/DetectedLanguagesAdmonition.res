module Lingui = Bindings.Lingui
module V = Bindings.JsValue
module L = LanguagePickerUi

type language = {code: string, name: string}

type props = {
  query: string,
  filters: SearchParams.filters,
  sort?: [#top | #latest],
  enabled: bool,
  onPressLanguage: string => unit,
}

type query = {
  query: string,
  filters: SearchParams.filters,
  sort: option<[#top | #latest]>,
  enabled: bool,
}

type page = {detectedQueryLanguages: Nullable.t<array<string>>}
type pages = {pages: array<Nullable.t<page>>}
type searchResult = {data: Nullable.t<pages>}

@module("#/state/queries/search-posts-v2")
external useSearchPostsV2Query: query => searchResult = "useSearchPostsV2Query"

module Admonition = {
  type props = {@as("type") kind: [#tip], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

let getCodes = data => {
  let? Some(data) = data->Nullable.toOption
  let? Some(first) = data.pages[0]
  let? Some(first) = first->Nullable.toOption
  first.detectedQueryLanguages->Nullable.toOption
}

module Prompt = {
  @react.component
  let make = (~languages, ~onPressLanguage) => {
    let {translate: l} = Lingui.useLingui()
    let link = (lang: language) =>
      React.jsx(
        DmStatusUi.inlineLink,
        dict{
          "label": V.toUnknown(l(Lingui.msgTag`Filter this search by ${Lingui.Text(lang.name)}`)),
          ...DmStatusUi.createStaticClick(() => onPressLanguage(lang.code)),
          "children": V.toUnknown(React.string(lang.name)),
        },
      )
    let length = languages->Array.length
    if length === 1 {
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`Are you searching for posts in ${Lingui.Element(
            link(languages->Array.getUnsafe(0)),
          )}?`,
        }),
      )
    } else if length === 2 {
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`Are you searching for posts in ${Lingui.Element(
            link(languages->Array.getUnsafe(0)),
          )} or ${Lingui.Element(link(languages->Array.getUnsafe(1)))}?`,
        }),
      )
    } else {
      let head = languages->Array.slice(~end=-1, ~start=0)
      let last = languages->Array.getUnsafe(length - 1)
      let renderHead = () =>
        head->Array.map(lang =>
          React.jsxKeyed(
            Lingui.transComponent,
            Lingui.msg({
              message: Lingui.macroElementTemplate`${Lingui.Element(link(lang))}, `,
              comment: "List formatting: {0}, {1}, {2}",
            }),
            ~key=lang.code,
            (),
          )
        )
      Lingui.trans(
        Lingui.msg({
          message: Lingui.macroElementTemplate`Are you searching for posts in ${Lingui.Element(
            React.array(renderHead()),
          )}or ${Lingui.Element(link(last))}?`,
          comment: "List formatting: {0}, {1}, or {2}",
        }),
      )
    }
  }
}

let \"DetectedLanguagesAdmonition" = React.component((props: props) => {
  let {query, filters, ?sort, enabled, onPressLanguage} = props
  let {appLanguage} = L.useLanguagePrefs()
  let augmentedQuery = React.useMemo1(
    () => Helpers.augmentSearchQuery(V.isTruthy(query) ? query : ""),
    [query],
  )
  let {data} = useSearchPostsV2Query({query: augmentedQuery, filters, sort, enabled})
  let languages = React.useMemo2(() => {
    let codes = data->getCodes->Option.getOr([])
    codes->Array.map(code => {code, name: L.codeToLanguageName(code, appLanguage)})
  }, (data, appLanguage))
  let lang = SearchParams.readFilter(filters, #lang)->Nullable.toOption
  if (
    languages->Array.length === 0 ||
      lang->Option.mapOr(false, lang =>
        lang !== "" && languages->Array.some(item => item.code === lang)
      )
  ) {
    React.null
  } else {
    <Admonition kind=#tip>
      <Prompt languages onPressLanguage />
    </Admonition>
  }
})
