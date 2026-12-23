type gifProps = {onRemove: unit => unit, gif: GifPickerTypes.gif}

type linkProps = {
  uri: string,
  hasQuote: bool,
  onRemove: unit => unit,
  style?: Bindings.NativeStyle.t,
}

let \"ExternalEmbedGif": React.component<gifProps>
let \"ExternalEmbedLink": React.component<linkProps>
