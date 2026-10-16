// Record the owner's explicit confirmation from this task; does not open the store.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const command = new Command('operator:record-owner-merch-release').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async id => (await client.get(`/${root}/appConfig/${id}`)).body;
  const store = await get('merchandiseStore');
  const payments = await get('paymentMethods');
  const commerce = await get('commerceSettings');
  const stripe = payments.fields.stripe?.mapValue?.fields || {};
  const protection = commerce.fields.profitProtection?.mapValue?.fields || {};
  if (store.fields.isOpen?.booleanValue !== false ||
      store.fields.launchScope?.stringValue !== 'de-stripe-15-v1' ||
      stripe.enabled?.booleanValue !== true || stripe.connected?.booleanValue !== true ||
      protection.enabled?.booleanValue !== true || protection.requireCostData?.booleanValue !== true) {
    throw new Error('Live launch settings differ; no acknowledgement written.');
  }
  console.log(JSON.stringify({preview: true, storeWillRemainClosed: true,
    confirmation: 'owner-reported full purchase/payment/order/notification check',
    fulfillment: 'manual PODpartner ordering after confirmed payment', maxDeliveryWeeks: 6}));
  if (!process.argv.includes('--apply')) return;
  const fields = {
    launchCostsReviewed: {booleanValue: true},
    launchReviewSource: {stringValue: 'owner-confirmed-in-chat-2026-10-16'},
    launchReviewBasis: {stringValue: 'Owner reports prior successful payment, order storage and notification; accepts existing cost calculation; manually orders PODpartner after payment.'},
    manualFulfillmentAfterPayment: {booleanValue: true},
    deliveryMaxWeeksAfterPayment: {integerValue: '6'},
  };
  await client.post(`/${root}:commit`, {writes: [
    ...[payments, commerce].map(d => ({verify: d.name, currentDocument: {updateTime: d.updateTime}})),
    {update: {name: store.name, fields}, updateMask: {fieldPaths: Object.keys(fields)},
      currentDocument: {updateTime: store.updateTime}, updateTransforms: [
        {fieldPath: 'launchCostsReviewedAt', setToServerValue: 'REQUEST_TIME'},
        {fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'},
      ]},
  ]});
  const saved = (await get('merchandiseStore')).fields;
  if (saved.isOpen?.booleanValue !== false || saved.launchCostsReviewed?.booleanValue !== true ||
      saved.deliveryMaxWeeksAfterPayment?.integerValue !== '6' ||
      saved.manualFulfillmentAfterPayment?.booleanValue !== true) throw new Error('Readback differs.');
  console.log(JSON.stringify({recordedOwnerConfirmation: true, storeOpen: false,
    manualFulfillmentAfterPayment: true, deliveryMaxWeeksAfterPayment: 6, verified: true}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
