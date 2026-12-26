@module("expo-clipboard") external setStringAsync: string => promise<unknown> = "setStringAsync"

@module("expo-clipboard") external setUrlAsync: string => promise<unknown> = "setUrlAsync"
