import type brandsGlyphMap from '../../../assets/nano-icons/nanoicons/icons-brands.glyphmap.json'
import type communityGlyphMap from '../../../assets/nano-icons/nanoicons/icons-community.glyphmap.json'
import type uiGlyphMap from '../../../assets/nano-icons/nanoicons/icons-ui.glyphmap.json'

export declare const glyphMaps: {
  ui: typeof uiGlyphMap
  brands: typeof brandsGlyphMap
  community: typeof communityGlyphMap
}

export type IconSet = keyof typeof glyphMaps
export type NanoGlyphName = {
  [S in IconSet]: keyof (typeof glyphMaps)[S]['i']
}[IconSet]
