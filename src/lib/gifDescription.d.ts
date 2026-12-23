export declare function createGIFDescription(
  tenorDescription: string,
  preferredAlt?: string,
): string
export declare function parseAltFromGIFDescription(description: string): {
  isPreferred: boolean
  alt: string
}
