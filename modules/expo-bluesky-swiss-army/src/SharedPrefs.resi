let setValue: (string, SwissArmyTypes.preferenceValue) => unknown
let removeValue: string => unknown
let getString: string => option<string>
let getNumber: string => option<float>
let getBool: string => option<bool>
let addToSet: (string, string) => unknown
let removeFromSet: (string, string) => unknown
let setContains: (string, string) => bool
