type result = {result: [#unknown | #sent | #cancelled]}

@module("expo-sms")
external sendSMSAsync: (array<string>, string) => promise<result> = "sendSMSAsync"
