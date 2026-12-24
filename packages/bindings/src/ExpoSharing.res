type options = {mimeType?: string, @as("UTI") uti?: string}
@module("expo-sharing") external shareAsync: (string, options) => promise<unit> = "shareAsync"

@module("expo-sharing") external isAvailable: unit => promise<bool> = "isAvailableAsync"
