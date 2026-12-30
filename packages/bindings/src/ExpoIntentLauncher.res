type activityOptions<'extra> = {
  @as("type") mimeType?: string,
  category?: string,
  extra?: 'extra,
  data?: string,
  flags?: int,
  packageName?: string,
  className?: string,
}

type activityResult = {resultCode: int, data?: string, extra?: dict<unknown>}

@module("expo-intent-launcher")
external getApplicationIcon: string => promise<string> = "getApplicationIconAsync"

@module("expo-intent-launcher")
external startActivity: (string, activityOptions<'extra>) => promise<activityResult> =
  "startActivityAsync"
