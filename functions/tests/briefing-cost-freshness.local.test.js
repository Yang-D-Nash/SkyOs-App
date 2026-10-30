"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {projectBillingFreshness} = require("../src/founder/source-freshness");
test("old billing period explains the gap without presenting old money as current", () => {
  const result = projectBillingFreshness({kpiProjectCostStatus:"period_mismatch",kpiProjectCostAvailablePeriod:"2026-04"}, {businessDate:"2026-10-30"});
  assert.equal(result.status,"missing"); assert.match(result.display,/2026-04/); assert.match(result.display,/nicht 0/);
});
test("missing, malformed or wrong currency amounts cannot become current costs", () => {
  for (const row of [{},{project_cost_mtd:0,project_cost_currency:"USD",project_cost_period:"2026-10",kpiProjectCostStatus:"actual"},
    {kpiProjectCostStatus:"period_mismatch",kpiProjectCostAvailablePeriod:"unexpected data"}]) {
    const result = projectBillingFreshness(row,{businessDate:"2026-10-30"});
    assert.equal(result.status,"missing"); assert.equal(result.source,null);
  }
});
test("a regenerated report does not refresh an older billing source", () => {
  const result = projectBillingFreshness({project_cost_mtd:0.17,project_cost_currency:"EUR",project_cost_period:"2026-10",
    kpiProjectCostStatus:"actual",project_cost_updated_at:"2026-10-20T12:00:00Z"},
  {businessDate:"2026-10-30",now:Date.parse("2026-10-30T12:00:00Z")});
  assert.equal(result.status,"stale"); assert.equal(result.ageHours,240); assert.match(result.display,/nicht automatisch/);
});
