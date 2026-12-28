module Style = NativeStyle
module Fixtures = AtmosphereFixtures

let view = {
  ...Fixtures.base,
  likeCount: 24.0,
  photoCount: 6.0,
  items: Array.fromInitializer(~length=6, index => {
    let odd = Int.mod(index, 2) !== 0
    let uri = odd ? Fixtures.kawaii : Fixtures.welcome
    Fixtures.photo(uri, 3, 4, Some(odd ? "A colorful pattern" : "Clouds in a bright blue sky"))
  }),
}

let busyView = {
  ...view,
  items: Array.concat([view.items[1]->Option.getOrThrow], view.items->Array.slice(~start=1)),
}

type example = {title: string, view: Fixtures.gallery, blur?: bool}

let examples = [
  {title: "D3 - blur and dark gradient", view},
  {title: "D2 - gradient-only fallback", view, blur: false},
  {title: "D3 - busy cover", view: busyView},
  {title: "D2 - busy cover, no blur", view: busyView, blur: false},
  {
    title: "Single photo, no preview stack",
    view: {...view, items: view.items->Array.slice(~start=0, ~end=1), photoCount: 1.0},
  },
  {
    title: "Two photos",
    view: {...view, items: view.items->Array.slice(~start=0, ~end=2), photoCount: 2.0},
  },
  {
    title: "Only some photos returned by the server",
    view: {...view, items: view.items->Array.slice(~start=0, ~end=3), photoCount: 12.0},
  },
  {title: "Title as caption, zero favorites", view: {...view, description: "", likeCount: 0.0}},
  {
    title: "No caption or known app",
    view: {...view, title: "", description: "", providerId: ?None},
  },
  {
    title: "Long author and caption",
    view: {
      ...view,
      description: String.repeat(view.description, 4),
      associatedProfiles: Nullable.make([
        Fixtures.profileView({
          ...Fixtures.author,
          displayName: "Riley Rivers with a very long display name 🌻",
          handle: "a-very-long-handle.example.com",
        }),
      ]),
    },
  },
]

@react.component
let make = () =>
  <NativeView testID="photoCardStorybook" style=RescriptUi.gapLg>
    <RescriptUi.Text>
      {React.string(
        "Mocked views have no associatedRefs, so Favorite is read-only. The stack previews photos but does not scroll or change the cover.",
      )}
    </RescriptUi.Text>
    {examples
    ->Array.map(({title, view, ?blur}) =>
      <NativeView key=title style=RescriptUi.gapMd>
        <RescriptUi.Heading2>{React.string(title)}</RescriptUi.Heading2>
        <PhotoCard view={Fixtures.galleryView(view)} ?blur />
        <PhotoCard variant=#compact view={Fixtures.galleryView(view)} ?blur />
      </NativeView>
    )
    ->React.array}
  </NativeView>

let \"PhotoCardStorybook" = make
