export const BLUE_HUE: 211
/** @deprecated Use the ALF alpha utility instead. */
export const transparentifyColor: (color: string, opacity: number) => string
export function lighten(hex: string, amount: number): string
export function darken(hex: string, amount: number): string
export function hexToRgb(hex: string): {r: number; g: number; b: number} | null
export function rgbToHex(r: number, g: number, b: number): string
export function contrastRatio(hexA: string, hexB: string): number | null
