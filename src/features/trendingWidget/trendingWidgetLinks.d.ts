// Temporary TypeScript boundary until the remaining callers move to ReScript.
export function createWidgetTopicUrl(
  link: string,
  input: {rank: number; recId?: string},
): string
export function parseWidgetTopicClick(
  url: URL,
): {path: string; rank: number; recId?: string} | undefined
export function parseWidgetExploreClick(url: URL): {size?: string} | undefined
export function stripWidgetTopicParams(path: string): string
