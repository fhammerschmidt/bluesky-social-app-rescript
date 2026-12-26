type appearance
type brandProps = {appearance: appearance, gradientId: string, size: float, pressed?: bool}
type platformProps = {id: ShareCatalogUi.id, size: float, pressed?: bool}
let useSharePlatformLabel: ShareCatalogUi.id => string
let \"INSTAGRAM_APPEARANCE": appearance
let \"BrandIcon": React.component<brandProps>
let \"SharePlatformIcon": React.component<platformProps>
let make: React.component<platformProps>

module Brand: {
  let make: React.component<brandProps>
}
