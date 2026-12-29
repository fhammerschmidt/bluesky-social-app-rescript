type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) =>
  <ContextMenuPortal.ProviderView>
    {children}
    <ContextMenuPortal.OutletView />
  </ContextMenuPortal.ProviderView>

let \"Provider" = make
