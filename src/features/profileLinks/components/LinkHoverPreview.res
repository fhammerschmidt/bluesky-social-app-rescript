type props = {url: string, children: React.element}
// Hover only exists on web; native long-press handles the destination.
let make = React.component(({children}: props) => children)
let \"LinkHoverPreview" = make
