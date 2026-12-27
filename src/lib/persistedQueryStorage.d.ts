export interface PersistedQueryStorage {
  getItem: (key: string) => Promise<string | null>
  setItem: (key: string, value: string) => Promise<void>
  removeItem: (key: string) => Promise<void>
}
export function createPersistedQueryStorage(id: string): PersistedQueryStorage
export function clearPersistedQueryStorage(id: string): Promise<void>
