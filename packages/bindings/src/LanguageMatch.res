@module("bcp-47-match") external basicFilter: (string, string) => array<string> = "basicFilter"

@module("bcp-47-match")
external basicFilterMany: (string, array<string>) => array<string> = "basicFilter"
