import {type DialogControlRefProps} from '#/components/Dialog/types'
interface IDialogContext {
  activeDialogs: React.RefObject<
    Map<string, React.RefObject<DialogControlRefProps | null>>
  >
  openDialogs: React.RefObject<Set<string>>
}
interface IDialogControlContext {
  closeAllDialogs(): boolean
  setDialogIsOpen(id: string, isOpen: boolean): void
  setFullyExpandedCount: React.Dispatch<React.SetStateAction<number>>
}
export function useDialogStateContext(): IDialogContext
export function useDialogStateControlContext(): IDialogControlContext
export function useDialogFullyExpandedCountContext(): number
export function Provider(props: React.PropsWithChildren): React.ReactNode
