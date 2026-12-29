@val
external content: @as("#/view/screens/Storybook/StorybookRoot") _ => promise<
  React.dynamicallyImportedModule<StorybookRoot.props>,
> = "import"

module Content = {
  let make = ReactElements.lazyModule(() => content())
}

type props = {route: {params?: {story?: string}}}

@react.componentWithProps
let make = ({route}: props) => {
  let storyId = route.params->Option.flatMap(params => params.story)
  <Layout.ScreenView testID="storybookScreen">
    <React.Suspense fallback=React.null>
      <Content storyId=?storyId />
    </React.Suspense>
  </Layout.ScreenView>
}

let \"StorybookScreen" = make
