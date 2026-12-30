type props = {}

@react.componentWithProps
let make = (_: props) => <>
  <RescriptUi.ThemeProvider theme=#light>
    <Theming />
  </RescriptUi.ThemeProvider>
  <RescriptUi.ThemeProvider theme=#dim>
    <Theming />
  </RescriptUi.ThemeProvider>
  <RescriptUi.ThemeProvider theme=#dark>
    <Theming />
  </RescriptUi.ThemeProvider>
</>

let default = make
