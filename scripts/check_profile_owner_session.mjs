// Source wiring, not real SDK/auth/write acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const android = 'androidApp/src/main/java/com/nash/skyos/';
const settingsModel = read(android + 'ui/viewmodel/SettingsViewModel.kt');
const consent = settingsModel.split('fun saveAiAccessConsent(enabled: Boolean) {')[1]?.split('private fun resetAccountSaveScopeIfNeeded')[0];
assert(consent && consent.includes('AppSessionStore.captureSession(uid)') &&
    consent.includes('consentSaveGate.begin(current.isSavingProfile || current.isSigningOut || current.isDeletingAccount,') &&
    consent.indexOf('setAccountSaving()') < consent.indexOf('viewModelScope.launch') &&
    consent.match(/if \(!isCurrent\(\)\) return@launch/g)?.length === 3 &&
    consent.includes('if (isCurrent()) failAccountAction') && consent.includes('consentSaveGate.finish(attempt)'),
    'Consent save must reserve synchronously and reject obsolete success, error and completion');
assert(settingsModel.includes('consentSaveGate.reset()') && settingsModel.includes('observedAccountEpoch == epoch'),
    'A new canonical session must release old consent loading state even for A-B-A');
assert(read(android + 'ui/screen/SettingsScreen.kt').includes('LaunchedEffect(ownerSessionEpoch, uiState.currentUserId, uiState.aiAccessEnabled)'),
    'Consent drafts reset with account/consent truth, not unrelated profile metadata');
const swift = 'Skydown App/';
const profile = read(android + 'ui/viewmodel/ProfileViewModel.kt');
assert(profile.includes('it.forSession(user, identityChanged)') && profile.includes('observedSessionGeneration != epoch'),
    'Profile reset must include same-UID session changes');
assert(profile.match(/if \(!isCurrent\(userId, identity\)\) return@launch/g)?.length >= 8,
    'Profile upload/delete replies need account guards');
assert(profile.includes('if (item.ownerId != userId) return'), 'Do not delete gallery items selected under a foreign account');
const nativeProfile = read(swift + 'ViewModels/LogIn/UserProfileViewModel.swift');
assert((read(android + 'ui/screen/ProfileScreen.kt').match(/enabled = !uiState\.isSavingProfile/g) || []).length >= 5 &&
  read(swift + 'Views/Profile/ProfileView.swift').includes('.disabled(viewModel.isSavingProfile)'),
  'Profile inputs must not accept newer text while their pending save can close the editor');
assert(nativeProfile.includes('if changed || !isEditing || !hasConfigured') && nativeProfile.includes('if isCurrent(userId, identity)'),
    'Swift profile must preserve ordinary edits and scope completion');
assert(nativeProfile.includes('guard self.isCurrent(userId, identity)'), 'Swift gallery callback must check the current generation');
const auth = read(swift + 'ViewModels/LogIn/AuthManager.swift');
assert(auth.includes('guard identity == sessionGeneration, updated.id == uid') && auth.includes('guard identity == sessionGeneration else { return userSession }'),
    'Late auth/profile responses must not replace the current session');
const home = read(android + 'ui/screen/HomeScreen.kt');
assert(home.includes('AppSessionStore.isCurrent(lease)') && home.includes('AppContainer.currentUser.value?.isPlatformOwner != true'),
    'Owner report/error delivery must recheck session and permission');
assert(home.match(/founderBriefingRequestToken != requestToken/g)?.length === 3,
    'Owner report lifecycle must reject responses invalidated by permission changes');
for (const file of ['ChatModerationStore', 'ChatOperationsStore']) {
    const store = read(swift + `ViewModels/Chat/${file}.swift`);
    assert(store.includes('setAccessChangeHandler') && store.includes('identity == generation')
        && store.includes('accessRevision += 1'), `${file} must clear private state and reject obsolete completions`);
}
const ownerModel = read(android + 'ui/viewmodel/ChatAdministrationViewModel.kt');
assert(ownerModel.includes('observeAccessChanges') && ownerModel.includes('clearPrivateState'),
    'Android owner editor must subscribe to session/permission resets');
assert(!nativeProfile.includes('import FirebaseFirestore') && nativeProfile.includes('UserProfileObservation'),
    'Profile presentation must depend on an observation protocol, not the SDK listener');
const persistence = read(swift + 'Services/Payments/CheckoutResumePersistence.swift');
assert(persistence.includes('CheckoutResumeCodec.encode') && persistence.includes('CheckoutResumeCodec.decode'),
    'Keychain persistence must use the same validated codec as memory tests');
for (const file of ['ManualMerchFulfillmentStore', 'MerchCatalogAdminStore']) {
    const store = read(swift + `Views/Shop/${file}.swift`);
    assert(store.includes('OwnerSessionContext.observe') && store.includes('OwnerSessionContext.revision')
        && store.includes('removeObserver(ownerObserver)'), `${file} must bind and release the owner context`);
}
assert(auth.includes('OwnerSessionContext.invalidate()') && auth.includes('oldValue?.role != userSession?.role'),
    'Canonical owner role changes must invalidate privileged editor lifetimes');
for (const file of ['MerchCatalogMaintenanceViewModel']) {
    const store = read(android + `ui/viewmodel/${file}.kt`);
    assert(store.includes('AppSessionStore.sessionGeneration.collect') && store.includes('AppSessionStore.isCurrent(openingLease)'),
        `${file} must reject A-B-A even if intermediate StateFlow values were conflated`);
}
const fulfillment = read(android + 'ui/viewmodel/ManualFulfillmentViewModel.kt');
const fulfillmentAccess = read(android + 'data/FirebaseManualFulfillmentAccess.kt');
assert(fulfillment.includes('access.observe(viewModelScope) { invalidate() }') && fulfillment.includes('access.isCurrent()') &&
    fulfillmentAccess.includes('AppSessionStore.sessionGeneration.collect') &&
    fulfillmentAccess.includes('AppSessionStore.isCurrent(openingLease)') &&
    fulfillmentAccess.includes('auth.currentUser?.uid == openingUID') &&
    fulfillmentAccess.includes('isPlatformOwner == true'),
    'Fulfillment state must consume the canonical account/owner gate through its injected adapter, including A-B-A');
const roles = read(swift + 'Services/Auth/AdminUserManagementStore.swift') + read(swift + 'ViewModels/Settings/ManagedUsersStateStore.swift');
assert(roles.includes('self.generation == attempt') && roles.includes('try await validate()')
    && roles.includes('data["uid"] as? String == userID') && roles.includes('"setManagedUserSettings"')
    && !roles.includes('.setData('), 'Role writes must use one validated server command, not a second client document write');
const membership = read(swift + 'Services/Payments/MembershipOpsCommandCenterStore.swift');
assert(membership.includes('OwnerSessionContext.observe') && membership.includes('revision == OwnerSessionContext.revision'),
    'Membership singletons must clear old private state and reject obsolete results');
const nativeRoles = read(android + 'data/AdminUserManagementRepository.kt');
assert(nativeRoles.includes('AppSessionStore.isCurrent(lease)') && nativeRoles.includes('data?.get("uid") == userId')
    && nativeRoles.includes('"setManagedUserSettings"') && nativeRoles.includes('user.managedSettingsRevision')
    && !nativeRoles.includes('SetOptions') && !nativeRoles.includes('.set('),
    'Android role writes must carry session/revision/target in one server command with no legacy fallback');
const review = read(android + 'ui/screen/SubscriptionReviewAdminDialog.kt');
assert(review.includes('key(projectOutbox, epoch)') && review.includes('AppSessionStore.isCurrent(lease)'),
    'Read-only payment/outbox screens must reset even across conflated account transitions');
console.log('Profile/Owner/checkout/roles/membership source wiring passed; no SDK auth, uploads or device acceptance.');
const backendRoot = read('functions/index.js');
assert(backendRoot.includes('await canonicalPrivilegedAccess.assertAdmin(auth)')
    && backendRoot.includes('await canonicalPrivilegedAccess.assertOwner(auth)')
    && backendRoot.includes('const callerRole = await canonicalPrivilegedAccess.role(request.auth)')
    && !backendRoot.includes('resolveRoleFromAuthClaims('),
    'Common backend gates and owner automation must not fall back to stale role claims');
const upload = read('functions/src/security/upload-slots.js');
assert(upload.includes('await privilegedAccess.role(auth)') && !upload.includes('resolveRoleFromClaims(auth)'),
    'Upload privileges must use the same canonical role policy');
const managedWriter = read('functions/src/security/managed-user-settings.js');
assert(managedWriter.includes('/entitlements/ai') && managedWriter.includes('entitlementChanged')
    && managedWriter.match(/const actorBarrier = await readLifecycle/g)?.length === 2,
    'Managed updates must recheck canonical entitlement and actor lifecycle at completion');
const legacyWriter = read('functions/src/security/roles.js');
assert(legacyWriter.includes('entitlementSnapshot?.data()') && legacyWriter.includes('entitlement.periodEndEpochSeconds > Date.now() / 1000'),
    'Legacy paid-plan preservation needs a current canonical entitlement, not stale profile billing fields');
for (const source of [managedWriter, legacyWriter]) {
    assert(source.includes('managedRoleProjections/') && source.includes('ownsFence(') && source.includes('markProjectionFailure('),
        'Managed and legacy claims writers must share the durable projection fence and check ownership');
}
