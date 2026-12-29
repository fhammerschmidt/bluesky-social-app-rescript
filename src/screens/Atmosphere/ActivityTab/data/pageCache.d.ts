export function usePageCache<Page extends object, Args, Value>(
  derive: (page: Page, args: Args, index: number) => Value,
): (page: Page, args: Args, index?: number) => Value
