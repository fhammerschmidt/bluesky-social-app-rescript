let isAvailable: bool
let shareText: string => promise<SwissArmyTypes.shareResult>
let getInstalledPackages: array<string> => promise<Null.t<array<string>>>
let shareTextToPackage: (string, string) => promise<unit>
