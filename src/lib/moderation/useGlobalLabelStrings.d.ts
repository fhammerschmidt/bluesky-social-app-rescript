export type GlobalLabelStrings = Record<
  string,
  {name: string; description: string}
>
export function useGlobalLabelStrings(): GlobalLabelStrings
