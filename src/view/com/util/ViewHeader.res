// Legacy header component; new callers should use Layout.Header.
type props = {
  title: string,
  subtitle?: string,
  showOnDesktop?: bool,
  showBorder?: bool,
  renderButton?: unit => Nullable.t<React.element>,
}

let make = React.component(({title, ?renderButton}: props) =>
  <LayoutHeaderUi.Outer>
    <LayoutHeaderUi.BackButton />
    <LayoutHeaderUi.Content>
      <LayoutHeaderUi.TitleText>{React.string(title)}</LayoutHeaderUi.TitleText>
    </LayoutHeaderUi.Content>
    <LayoutHeaderUi.Slot>
      {switch renderButton->Nullable.fromOption->Nullable.toOption {
      | Some(render) =>
        switch render() {
        | Nullable.Value(value) => value
        | _ => React.null
        }
      | None => React.null
      }}
    </LayoutHeaderUi.Slot>
  </LayoutHeaderUi.Outer>
)

let \"ViewHeader" = make
