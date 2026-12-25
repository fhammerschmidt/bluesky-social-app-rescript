module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module RenderChild = Bindings.ReactElements.RenderChild

type route = {screen: string, params?: dict<unknown>}
@unboxed type linkTarget = Path(string) | Route(route)

type props = {
  testID: string,
  title: string,
  leading?: React.element,
  children?: React.element,
  metadataText?: array<string>,
  loading?: bool,
  moderation: Nullable.t<Bindings.ProfileModeration.ui>,
  to?: linkTarget,
  openLabel?: string,
  openTestID?: string,
}

module OpenLink = {
  type props = {
    testID: string,
    to: linkTarget,
    label: string,
    size: [#tiny],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Loading = {
  type props = {size: [#md]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

let \"PreviewContent" = React.component((
  {
    testID,
    title,
    ?leading,
    ?children,
    ?metadataText,
    ?loading,
    moderation,
    ?to,
    ?openLabel,
    ?openTestID,
  }: props,
) => {
  let t = RescriptUi.useTheme()
  let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
  let metadataText = metadataText->Option.getOr([])
  let loading = loading->Option.getOr(false)
  let openTestID = openTestID->Option.getOr(`${testID}Open`)
  let body =
    <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
      {leading->Option.getOr(Bindings.ReactElements.undefined)}
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
        <RescriptUi.Text
          emoji=true style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}
        >
          {React.string(title)}
        </RescriptUi.Text>
        {loading ? <Loading size=#md /> : children->Option.getOr(Bindings.ReactElements.undefined)}
        {!loading && Array.length(metadataText) != 0
          ? <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
              {React.array(
                metadataText->Array.mapWithIndex((text, index) =>
                  <RescriptUi.Text
                    key={Int.toString(index)}
                    emoji=true
                    style={Style.Array([
                      RescriptUi.textSm,
                      Style.Object(t.atoms.text_contrast_medium),
                    ])}
                  >
                    {React.string(text)}
                  </RescriptUi.Text>
                ),
              )}
            </Bindings.NativeView>
          : React.null}
        {switch (to, openLabel) {
        | (Some(to), Some(openLabel))
          if !loading &&
          currentAccount->Option.flatMap(BadgeUi.accountStatus) !== Some("takendown") &&
          JsValue.isTruthy(to) &&
          JsValue.isTruthy(openLabel) =>
          <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
            <OpenLink testID=openTestID to label=openLabel size=#tiny color=#secondary>
              <ModerationDialogUi.ButtonText>
                {React.string(openLabel)}
              </ModerationDialogUi.ButtonText>
            </OpenLink>
          </Bindings.NativeView>
        | _ => React.null
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
  <ContentHider testID modui=moderation children={RenderChild.node(body)} />
})

let make = \"PreviewContent"
