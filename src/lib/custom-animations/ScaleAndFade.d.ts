export function ScaleAndFadeIn(): {
  animations: {opacity: number; transform: {scale: number}[]}
  initialValues: {opacity: number; transform: {scale: number}[]}
}
export function ScaleAndFadeOut(): ReturnType<typeof ScaleAndFadeIn>
