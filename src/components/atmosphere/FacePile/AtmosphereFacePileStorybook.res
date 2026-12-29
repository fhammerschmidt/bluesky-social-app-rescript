module Style = NativeStyle

let profiles = ["sam", "jo", "lee"]->Array.mapWithIndex((name, index) =>
  AtmosphereFixtures.profileView({
    did: "did:plc:storybook" ++ name,
    handle: name ++ ".example.com",
    avatar: Int.mod(index, 2) !== 0 ? AtmosphereFixtures.kawaii : AtmosphereFixtures.welcome,
  })
)

let examples = [
  ("One face", 1),
  ("Two faces", 2),
  ("Three faces", 3),
  ("Two faces and +2", 4),
  ("Two faces and +53", 55),
  ("Two faces and +1.2K", 1200),
]

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let muted = Style.Array([Style.Object(theme.atoms.text_contrast_medium)])
  <NativeView style={Style.Array([RescriptUi.gap2xl])}>
    {[("Action pill (22)", 22.0), ("App row (24)", 24.0)]
    ->Array.map(((title, size)) =>
      <NativeView key={Float.toString(size)} style={Style.Array([RescriptUi.gapMd])}>
        <RescriptUi.Heading2>{React.string(title)}</RescriptUi.Heading2>
        {examples
        ->Array.map(((label, count)) =>
          <NativeView
            key=label
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.justifyBetween,
            ])}
          >
            <RescriptUi.Text style=muted>{React.string(label)}</RescriptUi.Text>
            <FacePile
              profiles={profiles->Array.slice(~start=0, ~end=count)} count={Int.toFloat(count)} size
            />
          </NativeView>
        )
        ->React.array}
      </NativeView>
    )
    ->React.array}
    <NativeView style={Style.Array([RescriptUi.gapMd])}>
      <RescriptUi.Heading2>{React.string("On a surface")}</RescriptUi.Heading2>
      <RescriptUi.Text style=muted>
        {React.string("Rings take the surface's color to separate the faces.")}
      </RescriptUi.Text>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.pMd,
          RescriptUi.roundedMd,
          Style.Object(theme.atoms.bg_contrast_100),
        ])}
      >
        <FacePile
          profiles count=12.0 borderColor={RescriptUi.backgroundColor(theme.atoms.bg_contrast_100)}
        />
      </NativeView>
    </NativeView>
  </NativeView>
}

let \"FacePileStorybook" = make
