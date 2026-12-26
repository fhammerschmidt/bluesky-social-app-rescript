export type ShareResult = {
  status: 'shared' | 'dismissed'
  /** The app the user picked, if exposed by the native sharing API. */
  target?: string
}
export declare function shareUrl(url: string): Promise<ShareResult | undefined>
export declare function simpleShareText(text: string): Promise<void>
