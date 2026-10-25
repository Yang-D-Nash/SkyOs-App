// Local planning only. Observed DE price-table proceeds, not receipts or live quota changes.
const plans = [
  {id:'creator',grossCents:499,yearOneProceedsCents:294,yearTwoProceedsCents:356},
  {id:'studio',grossCents:999,yearOneProceedsCents:588,yearTwoProceedsCents:714},
];
const read = name => {
  const arg = process.argv.find(x=>x.startsWith(`--${name}=`));
  if (!arg) return null;
  const raw = arg.slice(name.length+3);
  if (!/^\d+$/.test(raw) || !Number.isSafeInteger(Number(raw))) throw Error(`Invalid cents: ${name}`);
  return Number(raw);
};
const other = read('other-variable-cents');
const refund = read('refund-reserve-cents');
const result = plans.map(plan=>{
  const provider = read(`${plan.id}-provider-budget-cents`);
  const complete = [provider,other,refund].every(Number.isSafeInteger);
  const deducted = complete ? provider+other+refund : null;
  if (complete && !Number.isSafeInteger(deducted)) throw Error('Scenario sum overflow');
  return {...plan,providerBudgetCents:provider,otherVariableCents:other,refundReserveCents:refund,
    scenarioComplete:complete,contributionBeforeFixedCostsAndIncomeTaxesCents:complete ?
      plan.yearOneProceedsCents-deducted : null,
    note:'Provider amount is a proposed reservation budget, not proven actual cost or an enforced limit.'};
});
console.log(JSON.stringify({currency:'EUR',store:'Apple Germany',observedOn:'2026-10-25',
  basis:'Displayed YEAR 1 PROCEEDS; no double subtraction of VAT/store fees.',
  productionChanges:false,profitGuaranteed:false,plans:result},null,2));
