---
title: Configure the Retail Insights Agent
description: Configure and test a Foundry agent using the Fabric Data Agent
---

## Prerequisites

* A published Fabric Data Agent over the authorized operational Gold tables
* Access to the Data Agent and its underlying Warehouse data
* An approved Foundry project and model deployment

The Warehouse contains copies of Gold tables. Refresh those copies before
testing if the Lakehouse data has changed.

## Configure the agent

1. In your Foundry project, create a text agent named
   `retail-insights-agent` and select an approved existing model deployment.
2. Under **Tools**, add **Fabric IQ (OneLake Catalog)**.
3. Filter for **Data agent**, select your published Data Agent, and add it.
4. Remove the default web search tool if it is not required.
5. In the agent instructions, require evidence-based answers, explicit time
   periods, metric definitions, British pounds, and clear limitations. Separate
   observations from assumptions and correlation from causation.
6. Save the agent.

Fabric IQ is a preview feature. Check availability, data processing boundaries,
permissions, and potential costs for your environment. Do not include
unreviewed feedback unless its use is explicitly authorized.

## Test against the Warehouse

Run the September Electronics query in
[benchmark.sql](../sql/benchmark.sql), and record the results. Then ask the
agent:

```text
Analyze why ESPC Retail Group sales declined. Use the governed
sales, returns, refunds, and inventory data. Identify the strongest
evidence, separate observations from assumptions, and recommend
three prioritized actions. Include the metrics and period used.
```

Check that the agent calls the Data Agent tool, states the periods and
limitations, and matches the SQL numbers. Test an unsupported question and
verify that the answer does not invent evidence. Record unavailable features
as blocked or not run.

The portal-configured agent's original definition is not included in this
package. These are configuration steps, not an exported or tested deployment
template.
