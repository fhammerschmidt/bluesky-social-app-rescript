module Style = NativeStyle
module Ui = RescriptUi

module ThemeMenu = {
  type props = {}
  @module("#/view/screens/Storybook/ThemeMenu") external make: React.component<props> = "ThemeMenu"
}

module Loading = {
  @react.component
  let make = () =>
    <NativeView
      style={Style.Array([Ui.alignCenter, Ui.py5xl])}
      accessible=true
      accessibilityRole=#progressbar
      accessibilityLabel="Loading story"
      accessibilityHint=""
    >
      {React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xl")})}
    </NativeView>
}

module Content = {
  @react.component
  let make = (~storyId: option<string>) => {
    let story = Stories.findStory(storyId)
    React.useLayoutEffect0(() => {
      if AppEnv.isWeb {
        BrowserNavigation.scrollWindowTo({top: 0., behavior: #instant})
      }
      None
    })
    <Layout.ContentView testID="storybookContent" keyboardShouldPersistTaps=#handled>
      {switch story {
      | Some(story) =>
        <NativeView
          testID="storybookSelectedStory"
          style={Style.Array([
            Ui.pXl,
            Ui.gap5xl,
            Style.Object(dict{"paddingBottom": JsValue.toUnknown(100.)}),
          ])}
        >
          <React.Suspense key=story.id fallback={<Loading />}>
            {React.jsx(story.component, ({}: Stories.emptyProps))}
          </React.Suspense>
        </NativeView>
      | None =>
        <NativeView testID="storybookContents" style={Style.Array([Ui.pXl, Ui.gapXl])}>
          {switch storyId {
          | Some(id) if id !== "" =>
            <Typography.TextView>
              {React.string(`Unknown story “${id}”. Choose a story below.`)}
            </Typography.TextView>
          | _ => ReactElements.falseNode
          }}
          {React.array(
            Stories.storyGroups->Array.map(group =>
              <NativeView key=group.title style=Ui.gapMd>
                {React.jsx(Typography.\"H2", {children: React.string(group.title)})}
                <NativeView style={Style.Array([Ui.alignStart, Ui.gapMd])}>
                  {React.array(
                    group.stories->Array.map(item =>
                      <Link.InlineText
                        key=item.id
                        to={Link.Route({screen: "Debug", params: dict{"story": item.id}})}
                        label=item.title
                        testID={`storybookLink-${item.id}`}
                        style=Ui.textMd
                      >
                        {React.string(item.title)}
                      </Link.InlineText>
                    ),
                  )}
                </NativeView>
              </NativeView>
            ),
          )}
        </NativeView>
      }}
    </Layout.ContentView>
  }
}

type props = {storyId?: string}

@react.componentWithProps
let make = ({?storyId}: props) => {
  let title = Stories.findStory(storyId)->Option.mapOr("Storybook", story => story.title)
  <>
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>{React.string(title)}</LayoutHeader.TitleTextView>
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView>
        <ThemeMenu />
      </LayoutHeader.SlotView>
    </LayoutHeader.OuterView>
    <Content key={storyId->Option.getOr("contents")} storyId />
  </>
}

let default = make
