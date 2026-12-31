// Transitional declarations for the unchanged TypeScript parser tests.
export type Params = Record<string, string>
export function parseSearchQuery(rawQuery: string): {
  query: string
  params: Params
}
