type result = {language: string, confidence: float}

@module("@bsky.app/expo-guess-language")
external guessAsync: string => promise<array<result>> = "guessLanguageAsync"
