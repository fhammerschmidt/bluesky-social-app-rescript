// The native preferences store contains more fields than the current app UI
// can edit, including nested mute data. Preserve the open foreign dictionary.
type preferences = dict<unknown>

type handler = {
  getAllPrefsAsync: unit => promise<Nullable.t<preferences>>,
  getBoolAsync: string => promise<bool>,
  getStringAsync: string => promise<Null.t<string>>,
  getStringArrayAsync: string => promise<Null.t<array<string>>>,
  setBoolAsync: (string, bool) => promise<unit>,
  setStringAsync: (string, string) => promise<unit>,
  setStringArrayAsync: (string, array<string>) => promise<unit>,
  addToStringArrayAsync: (string, string) => promise<unit>,
  removeFromStringArrayAsync: (string, string) => promise<unit>,
  addManyToStringArrayAsync: (string, array<string>) => promise<unit>,
  removeManyFromStringArrayAsync: (string, array<string>) => promise<unit>,
  setBadgeCountAsync: float => promise<unit>,
}
