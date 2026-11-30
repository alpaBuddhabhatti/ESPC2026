# Additional labs — ESPC Retail
Optional extensions after the core workshop. No new pipelines or notebooks required. Use only your own DEV workspace.
- [A1 Store expenses — full load](A1_Store_Expenses/README.md)
- [A2 Store expenses — incremental](A2_Store_Expenses_Delta/README.md) (requires A1 and configured Lab 2.1)
- [A3 Focused retail Data Agent](A3_Retail_Data_Agent/README.md) (independent of A1/A2; requires Lab 4)
The uploaded combined full/delta scenario is represented by A1 followed by A2, not a second full load. Existing store IDs 1 Manchester, 2 London, 3 Birmingham match the expense fixtures. Expenses are a separate operating-cost measure, not a deduction from existing sales benchmarks. Static review against 30 November DEV definitions and GitHub source fixtures completed; no live Fabric execution or clean ZIP import test. The incremental configuration live DDL was not exported. Stop if preflight fails.