export function useLoadMetrics(input: {
  hasData: boolean
  isError: boolean
  itemCount: number
  pages?: readonly (readonly unknown[])[]
}): {logRefresh: () => void}
