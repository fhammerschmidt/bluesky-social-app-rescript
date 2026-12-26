import {type ComponentType, type ReactNode} from 'react'

import {
  type TranslationFunction,
  type TranslationOptions,
  type TranslationState,
} from './translation/types'
export {guessLanguage} from './translation/TranslationLanguage'
export * from './translation/types'
export function useTranslate(options: TranslationOptions): {
  translationState: TranslationState
  translate: TranslationFunction
  clearTranslation: () => void
}
export const Provider: ComponentType<{children?: ReactNode}>
export const make: ComponentType<{children?: ReactNode}>
