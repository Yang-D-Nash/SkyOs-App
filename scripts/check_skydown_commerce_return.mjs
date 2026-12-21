#!/usr/bin/env node
// Static source evidence only, not behavioral, payment, or device acceptance.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const catalog = read('functions/src/requests/production-packages.json');
assert.equal(read(ios + 'Models/ProductionCalculator/production-packages.json'), catalog);
assert.equal(read('androidApp/src/main/assets/production-packages.json'), catalog);
const packages = JSON.parse(catalog).bereiche.flatMap(group => group.pakete);
assert.equal(packages.length, 15);
assert(packages.every(pack => pack.preis === null ? !pack.ab && !pack.steuer :
  pack.preis > 0 && ['brutto', 'netto · B2B'].includes(pack.steuer)));

const swiftInquiry = read(ios + 'Views/ProductionCalculator/ProductionPackageView.swift');
const androidInquiry = read(android + 'screen/ProductionPackageSheet.kt');
assert(swiftInquiry.includes('if draftPackageID != package.id { resetSelection() }') &&
  swiftInquiry.includes('replacementPackage = package') &&
  swiftInquiry.includes('store.submit(package: selected.id, version: catalog.stand, fields: values)'));
assert(androidInquiry.includes('if (draftPackageId != pack.id) {') &&
  androidInquiry.includes('replacement = pack') &&
  androidInquiry.includes('state.send(chosen.id, catalog.version, values)'));
const androidOverviewReturn = androidInquiry.split('fun returnToOverview() {')[1]?.split('fun choosePackage')[0];
assert(androidOverviewReturn?.includes('val packageId = selectedId') &&
  androidOverviewReturn.includes('group.packages.indexOfFirst { it.id == packageId }') &&
  androidOverviewReturn.includes('overviewScroll.requestScrollToItem(') &&
  androidOverviewReturn.includes('selectedId = null') &&
  androidOverviewReturn.includes('review = false') &&
  !androidOverviewReturn.includes('reset()') &&
  swiftInquiry.includes('proxy.scrollTo("production.package.') &&
  swiftInquiry.includes('role: .muted) { selected = nil }'),
  'Return must keep the package draft and use the exact previous package as the scroll anchor.');
assert(androidInquiry.includes('TopAppBar(') &&
  androidInquiry.includes('state.receipt == null && (hasDraft || hasAttempt)) confirmExit = true') &&
  androidInquiry.includes('production_package_sheet_request_named'),
  'Android package navigation must keep draft protection and package-specific accessible actions.');

const swiftShop = read(ios + 'Views/Shop/ShopView.swift');
const swiftDetail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
const androidShop = read(android + 'screen/ShopScreen.kt');
const androidBar = read(android + 'component/MerchDetailPurchaseBar.kt');
assert(swiftShop.includes('requestedSession == authManager.currentSessionIdentity') &&
  swiftShop.includes('shop.detail.return_to_piece') &&
  swiftDetail.includes('MerchProductOptions.retained(restoredChoice.color, in: availableColors)'));
assert(androidShop.includes('choice.sessionGeneration == AppSessionStore.sessionGeneration.value') &&
  androidShop.includes('shop.detail.return_to_piece') &&
  androidShop.includes('MerchProductOptions.retained(restoredChoice.color, colorOptions)'));
assert(swiftDetail.includes('orders.meta.subtotal') && swiftDetail.includes('shop.detail.price.shipping_checkout'));
assert(androidBar.includes('R.string.order_subtotal') && androidBar.includes('R.string.shop_detail_price_shipping_checkout'));
console.log('SKYDOWN commerce: 15 consistent packages, same-package draft return, session-scoped variant return and subtotal copy.');
