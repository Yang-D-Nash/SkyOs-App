package com.nash.skyos.ui.screen

import androidx.compose.material3.Surface

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Message
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.PermMedia
import androidx.compose.material.icons.filled.Save
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.key
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import coil3.compose.AsyncImage
import coil3.compose.SubcomposeAsyncImage
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.skydownContentSizeRevealSpec
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownCinemaTokens
import com.nash.skyos.ui.component.SkydownWorldPhoto
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.ProfileGalleryItem
import com.nash.skyos.ui.model.ProfileMediaType
import com.nash.skyos.ui.viewmodel.ProfileViewModel
import com.skydown.shared.model.User
import com.skydown.shared.model.UserQuotaPlan
import com.skydown.shared.model.UserRole
import com.skydown.shared.model.hasAiDataSharingConsent
import com.skydown.shared.model.resolvedQuotaPlan
import com.skydown.shared.model.resolvedRole
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlinx.coroutines.delay

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProfileScreen(
    onBack: () -> Unit,
    onOpenSettings: () -> Unit = {},
    viewModel: ProfileViewModel = viewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val legalSettings by AppContainer.legalContentRepository.settings.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val profileOpenInstagramFailed = stringResource(R.string.profile_open_instagram_failed)
    val profileOpenWhatsAppFailed = stringResource(R.string.profile_open_whatsapp_failed)
    var feedbackMessage by remember { mutableStateOf<String?>(null) }
    var feedbackType by remember { mutableStateOf(ToastType.Info) }
    var profileFeedback by remember(uiState.currentUser?.id) { mutableStateOf<String?>(null) }
    var profileFeedbackFailed by remember(uiState.currentUser?.id) { mutableStateOf(false) }
    var selectedGalleryItem by remember { mutableStateOf<ProfileGalleryItem?>(null) }
    var pendingGalleryDeletion by remember { mutableStateOf<ProfileGalleryItem?>(null) }
    var pickerEpoch by remember { mutableLongStateOf(-1L) }
    LaunchedEffect(uiState.accountRevision) {
        selectedGalleryItem = null; pendingGalleryDeletion = null
        profileFeedback = null; feedbackMessage = null
    }
    val avatarPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        if (uri != null && pickerEpoch == com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
            viewModel.uploadAvatar(uri, context.contentResolver)
        }
    }
    val imagePicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        if (uri != null && pickerEpoch == com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
            viewModel.uploadMedia(ProfileMediaType.Image, uri, context.contentResolver)
        }
    }

    LaunchedEffect(uiState.isEditing) { if (uiState.isEditing) profileFeedback = null }
    val profileWorking = uiState.isSavingProfile || uiState.isUploadingAvatar || uiState.isUploadingMedia
    LaunchedEffect(profileWorking) { if (profileWorking) profileFeedback = null }
    LaunchedEffect(uiState.toastMessage, uiState.errorMessage) {
        when {
            !uiState.toastMessage.isNullOrBlank() -> {
                feedbackMessage = uiState.toastMessage
                feedbackType = ToastType.Success
                profileFeedback = uiState.toastMessage
                profileFeedbackFailed = false
                viewModel.clearMessages()
            }

            !uiState.errorMessage.isNullOrBlank() -> {
                feedbackMessage = uiState.errorMessage
                feedbackType = ToastType.Error
                profileFeedback = uiState.errorMessage
                profileFeedbackFailed = true
                viewModel.clearMessages()
            }
        }
    }

    LaunchedEffect(feedbackMessage) {
        if (!feedbackMessage.isNullOrBlank()) {
            delay(3000)
            feedbackMessage = null
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        title = stringResource(R.string.profile_title),
                        subtitle = stringResource(R.string.profile_subtitle),
                    )
                },
                navigationIcon = {
                    SkydownPremiumIconAction(
                        icon = Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = stringResource(R.string.common_back),
                        onClick = onBack,
                        modifier = Modifier.padding(start = 4.dp),
                        accent = MaterialTheme.colorScheme.primary,
                        size = 40.dp,
                        iconSize = 19.dp,
                    )
                },
                colors = skydownTopBarColors(),
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Identity),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding)
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 16.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
            ) {
                profileFeedback?.let { message ->
                    SkydownPremiumStatePanel(title = if (profileFeedbackFailed) "Änderung nicht bestätigt" else "Änderung bestätigt",
                        body = message, actionLabel = "Ausblenden", onAction = { profileFeedback = null },
                        tone = if (profileFeedbackFailed) SkydownFeedbackTone.Error else SkydownFeedbackTone.Success)
                }
                ProfileHeroCard(
                    uiState = uiState,
                    onOpenInstagram = {
                        normalizedInstagramUri(uiState.instagramHandle)?.let {
                            openExternalUri(
                                context = context,
                                uri = it,
                                missingMessage = profileOpenInstagramFailed,
                            )
                        }
                    },
                    onOpenWhatsApp = {
                        normalizedWhatsAppUri(uiState.whatsApp)?.let {
                            openExternalUri(
                                context = context,
                                uri = it,
                                missingMessage = profileOpenWhatsAppFailed,
                            )
                        }
                    },
                    onEditToggle = { viewModel.setEditing(!uiState.isEditing) },
                    onPickAvatar = {
                        pickerEpoch = com.nash.skyos.data.AppSessionStore.sessionGeneration.value
                        avatarPicker.launch(
                            PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                        )
                    },
                    onDeleteAvatar = if (!uiState.currentUser?.profileImageURL.isNullOrBlank()) {
                        { context ->
                            val current = viewModel.uiState.value
                            val expected = com.nash.skyos.ui.component.ProfileAvatarRemovalContext(current.currentUser?.id,
                                current.accountRevision, current.currentUser?.profileImageURL)
                            if (context == expected && current.canEditCurrentProfile && !current.isSavingProfile &&
                                !current.isUploadingAvatar && !current.isUploadingMedia) viewModel.deleteAvatar()
                        }
                    } else {
                        null
                    },
                    canToggleEditing = !uiState.isSavingProfile && !uiState.isUploadingAvatar && !uiState.isUploadingMedia,
                    onPickGalleryImage = {
                        pickerEpoch = com.nash.skyos.data.AppSessionStore.sessionGeneration.value
                        imagePicker.launch(
                            PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                        )
                    },
                )

                ProfileQuickActionsCard(
                    isEditing = uiState.isEditing,
                    canEdit = uiState.canEditCurrentProfile,
                    canTriggerPrimaryActions = uiState.canEditCurrentProfile
                        && !uiState.isSavingProfile
                        && !uiState.isUploadingAvatar
                        && !uiState.isUploadingMedia,
                    onToggleEdit = { viewModel.setEditing(!uiState.isEditing) },
                )

                if (uiState.isEditing && uiState.canEditCurrentProfile) {
                    SkydownCard {
                        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                            Text(
                                text = stringResource(R.string.profile_edit_title),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.SemiBold,
                            )

                            SkydownPremiumTextField(
                                value = uiState.username,
                                onValueChange = viewModel::updateUsername,
                                label = stringResource(R.string.settings_profile_username),
                                enabled = !uiState.isSavingProfile,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            SkydownPremiumTextField(
                                value = uiState.profileTagline,
                                onValueChange = viewModel::updateProfileTagline,
                                label = stringResource(R.string.settings_profile_tagline),
                                enabled = !uiState.isSavingProfile,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            SkydownPremiumTextField(
                                value = uiState.instagramHandle,
                                onValueChange = viewModel::updateInstagramHandle,
                                label = stringResource(R.string.settings_profile_instagram),
                                enabled = !uiState.isSavingProfile,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            SkydownPremiumTextField(
                                value = uiState.whatsApp,
                                onValueChange = viewModel::updateWhatsApp,
                                label = stringResource(R.string.settings_profile_whatsapp),
                                enabled = !uiState.isSavingProfile,
                                modifier = Modifier.fillMaxWidth(),
                            )
                            SkydownPremiumTextField(
                                value = uiState.profileBio,
                                onValueChange = viewModel::updateProfileBio,
                                label = stringResource(R.string.settings_profile_bio),
                                enabled = !uiState.isSavingProfile,
                                modifier = Modifier.fillMaxWidth(),
                                singleLine = false,
                                minLines = 4,
                            )

                            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                                BrandActionButton(
                                    text = stringResource(R.string.common_cancel),
                                    onClick = { viewModel.setEditing(false) },
                                    accent = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.weight(1f),
                                    filled = false,
                                    enabled = !uiState.isSavingProfile,
                                )
                                BrandActionButton(
                                    text = if (uiState.isSavingProfile) {
                                        stringResource(R.string.profile_saving)
                                    } else {
                                        stringResource(R.string.common_save)
                                    },
                                    onClick = viewModel::saveProfile,
                                    accent = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.weight(1f),
                                    icon = Icons.Default.Save,
                                    isLoading = uiState.isSavingProfile,
                                )
                            }
                        }
                    }
                }

                if (uiState.isUploadingAvatar || uiState.isUploadingMedia) {
                    ProfileUploadStatusCard(
                        title = if (uiState.isUploadingAvatar) {
                            stringResource(R.string.profile_upload_avatar_title)
                        } else {
                            stringResource(R.string.profile_upload_gallery_title)
                        },
                        detail = if (uiState.isUploadingAvatar) {
                            stringResource(R.string.profile_upload_avatar_detail)
                        } else {
                            stringResource(R.string.profile_upload_gallery_detail)
                        },
                    )
                }

                ProfileGalleryCard(
                    uiState = uiState,
                    onPickImage = {
                        pickerEpoch = com.nash.skyos.data.AppSessionStore.sessionGeneration.value
                        imagePicker.launch(
                            PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                        )
                    },
                    onOpenItem = { item ->
                        selectedGalleryItem = item
                    },
                    onDeleteItem = if (uiState.canEditCurrentProfile) {
                        { item -> pendingGalleryDeletion = item }
                    } else {
                        null
                    },
                )

                ProfileActivitySection(uiState)

                ProfileTrustCard(
                    supportEmail = legalSettings.resolvedSupportEmail,
                    onSupport = onOpenSettings,
                    onOpenSettings = onOpenSettings,
                )

            }

            ToastHost(
                message = feedbackMessage,
                type = feedbackType,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = 16.dp),
            )

            selectedGalleryItem?.let { item ->
                ProfileImageViewerDialog(
                    item = item,
                    onDismiss = { selectedGalleryItem = null },
                )
            }
            pendingGalleryDeletion?.let { item ->
                AlertDialog(
                    modifier = Modifier.testTag("profile.gallery.delete.dialog"),
                    onDismissRequest = { pendingGalleryDeletion = null },
                    title = { Text(stringResource(R.string.profile_gallery_delete_confirm)) },
                    text = { Text(item.title) },
                    confirmButton = {
                        TextButton(
                            modifier = Modifier.testTag("profile.gallery.confirm_delete"),
                            onClick = {
                                pendingGalleryDeletion = null
                                viewModel.deleteGalleryItem(item)
                            },
                        ) { Text(stringResource(R.string.common_delete), color = MaterialTheme.colorScheme.error) }
                    },
                    dismissButton = {
                        TextButton(onClick = { pendingGalleryDeletion = null }) {
                            Text(stringResource(R.string.common_cancel))
                        }
                    },
                )
            }
        }
    }
}

@OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)
@Composable
private fun ProfileHeroCard(
    uiState: com.nash.skyos.ui.viewmodel.ProfileUiState,
    onOpenInstagram: () -> Unit,
    onOpenWhatsApp: () -> Unit,
    onEditToggle: () -> Unit,
    onPickAvatar: () -> Unit,
    onDeleteAvatar: ((com.nash.skyos.ui.component.ProfileAvatarRemovalContext) -> Unit)?,
    canToggleEditing: Boolean,
    onPickGalleryImage: () -> Unit,
) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val isUploadingImageFlow = uiState.isUploadingAvatar || uiState.isUploadingMedia
    val photoHeight = (if (largeText) SkydownCinemaTokens.worldPhotoAccessibleHeight
        else SkydownCinemaTokens.worldPhotoHeight).dp
    val heroImage = listOf(
        uiState.currentUser?.profileImageURL,
        uiState.filteredItems.firstOrNull()?.thumbnailUrl,
        uiState.filteredItems.firstOrNull()?.mediaUrl,
    ).firstNotNullOfOrNull { source ->
        source?.trim()?.takeIf { candidate ->
            val uri = Uri.parse(candidate)
            candidate.isNotEmpty() && uri.scheme?.lowercase(Locale.ROOT) in setOf("https", "http") && !uri.host.isNullOrBlank()
        }
    }

    Column(Modifier.fillMaxWidth()) {
        Box(Modifier.fillMaxWidth()) {
            if (heroImage != null) {
                SkydownWorldPhoto(
                    backgroundImageUrl = heroImage,
                    world = SkydownAtmosphereWorld.Identity,
                    modifier = Modifier.fillMaxWidth().height(photoHeight),
                )
            }

            // Reading content is a sibling, fully below the photograph's clear point.
            Column(Modifier.fillMaxWidth()) {
                if (heroImage != null) {
                    Spacer(Modifier.height(photoHeight * SkydownCinemaTokens.photoBottomClear))
                }
                Column(
                    modifier = Modifier.fillMaxWidth().padding(SkydownCinemaTokens.worldStagePadding.dp),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSection),
                ) {
                    FlowRow(maxItemsInEachRow = if (largeText) 1 else 2,
                        horizontalArrangement = Arrangement.spacedBy(10.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        ProfileHeroInfoPill(title = stringResource(R.string.profile_role), value = profileRoleTitle(uiState.currentUser))
                        ProfileHeroInfoPill(title = stringResource(R.string.membership_current_plan), value = profilePlanTitle(uiState.currentUser))
                    }

                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
                        FlowRow(modifier = Modifier.fillMaxWidth(),
                            maxItemsInEachRow = if (largeText) 1 else 2,
                            horizontalArrangement = Arrangement.spacedBy(16.dp),
                            verticalArrangement = Arrangement.spacedBy(16.dp)) {
                            ProfileAvatar(
                                imageUrl = uiState.currentUser?.profileImageURL,
                                fallbackText = uiState.username.ifBlank { "G" },
                                size = 96.dp,
                            )

                            Column(
                                modifier = Modifier.weight(1f),
                                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                            ) {
                                Text(
                                    text = uiState.username.ifBlank { "22kydwn User" },
                                    style = MaterialTheme.typography.headlineSmall,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.onSurface,
                                )

                                if (uiState.profileTagline.isNotBlank()) {
                                    Text(
                                        text = uiState.profileTagline,
                                        style = MaterialTheme.typography.bodyMedium,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    )
                                }

                                if (uiState.profileBio.isNotBlank()) {
                                    Text(
                                        text = uiState.profileBio,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        maxLines = if (largeText) Int.MAX_VALUE else 2,
                                    )
                                }

                                FlowRow(maxItemsInEachRow = if (largeText) 1 else 2,
                                    horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    if (normalizedInstagramUri(uiState.instagramHandle) != null) {
                                        ProfileSocialButton(
                                            title = stringResource(R.string.settings_profile_instagram),
                                            icon = Icons.Default.CameraAlt,
                                            onClick = onOpenInstagram,
                                        )
                                    }

                                    if (normalizedWhatsAppUri(uiState.whatsApp) != null) {
                                        ProfileSocialButton(
                                            title = stringResource(R.string.settings_profile_whatsapp),
                                            icon = Icons.AutoMirrored.Filled.Message,
                                            onClick = onOpenWhatsApp,
                                        )
                                    }
                                }
                            }
                        }

                        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            ProfileHeroInfoPill(title = stringResource(R.string.profile_images), value = uiState.imageCount.toString(), modifier = Modifier.weight(1f))
                            ProfileHeroInfoPill(
                                title = stringResource(R.string.profile_links),
                                value = listOfNotNull(
                                    normalizedInstagramUri(uiState.instagramHandle),
                                    normalizedWhatsAppUri(uiState.whatsApp),
                                ).size.toString(),
                                modifier = Modifier.weight(1f),
                            )
                        }
                    }
                }
            }

        }
        if (uiState.canEditCurrentProfile) {
            com.nash.skyos.ui.component.ProfileHeaderActions(
                isEditing = uiState.isEditing, canEdit = canToggleEditing,
                removalContext = com.nash.skyos.ui.component.ProfileAvatarRemovalContext(uiState.currentUser?.id,
                    uiState.accountRevision, uiState.currentUser?.profileImageURL),
                canUpload = !isUploadingImageFlow && !uiState.isSavingProfile,
                onEdit = onEditToggle, onAvatar = onPickAvatar, onGallery = onPickGalleryImage,
                onRemoveAvatar = onDeleteAvatar,
            )
        }
    }
}

@Composable
private fun ProfileGalleryCard(
    uiState: com.nash.skyos.ui.viewmodel.ProfileUiState,
    onPickImage: () -> Unit,
    onOpenItem: (ProfileGalleryItem) -> Unit,
    onDeleteItem: ((ProfileGalleryItem) -> Unit)?,
) {
    var galleryPage by rememberSaveable(uiState.currentUser?.id) { mutableIntStateOf(0) }
    val itemIds = uiState.filteredItems.map { it.id }
    com.nash.skyos.ui.component.SkydownResetOnRealChange("${uiState.currentUser?.id}\u0001${itemIds.hashCode()}") { galleryPage = 0 }
    val lastPage = (uiState.filteredItems.size - 1).coerceAtLeast(0) / 8
    val currentPage = galleryPage.coerceIn(0, lastPage)
    val visibleItems = uiState.filteredItems.drop(currentPage * 8).take(8)
    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
                    Text(
                        text = stringResource(R.string.profile_gallery),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold,
                    )
                    Text(
                        text = stringResource(R.string.profile_gallery_subtitle),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }

                if (uiState.canEditCurrentProfile) {
                    ProfileGalleryActionButton(
                        title = if (uiState.isUploadingMedia) stringResource(R.string.profile_loading) else stringResource(R.string.profile_image_short),
                        icon = Icons.Default.PermMedia,
                        onClick = onPickImage,
                        enabled = !uiState.isUploadingAvatar && !uiState.isUploadingMedia,
                    )
                }
            }

            if (uiState.filteredItems.isEmpty()) {
                ProfileGalleryEmptyState(canEdit = uiState.canEditCurrentProfile)
            } else {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    val columns = if (LocalDensity.current.fontScale >= 1.5f) 1 else 2
                    visibleItems.chunked(columns).forEach { rowItems ->
                        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                            rowItems.forEach { item ->
                                GalleryTile(
                                    item = item,
                                    modifier = Modifier.weight(1f),
                                    canDelete = uiState.canEditCurrentProfile,
                                    onDelete = if (onDeleteItem != null) {
                                        { onDeleteItem(item) }
                                    } else {
                                        null
                                    },
                                ) {
                                    onOpenItem(item)
                                }
                            }
                            repeat(columns - rowItems.size) {
                                Spacer(modifier = Modifier.weight(1f))
                            }
                        }
                    }
                    if (lastPage > 0) Row(modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically) {
                        TextButton(onClick = { galleryPage = currentPage - 1 }, enabled = currentPage > 0) {
                            Text(stringResource(R.string.profile_gallery_page_previous))
                        }
                        Text("${currentPage + 1} / ${lastPage + 1}", style = MaterialTheme.typography.bodySmall)
                        TextButton(onClick = { galleryPage = currentPage + 1 }, enabled = currentPage < lastPage) {
                            Text(stringResource(R.string.profile_gallery_page_next))
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ProfileActivitySection(uiState: com.nash.skyos.ui.viewmodel.ProfileUiState) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    Column(Modifier.animateContentSize(animationSpec = skydownContentSizeRevealSpec()),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        BrandActionButton(
            text = stringResource(if (expanded) R.string.profile_activity_hide else R.string.profile_activity_show),
            onClick = { expanded = !expanded },
            accent = MaterialTheme.colorScheme.primary,
            filled = false,
            modifier = Modifier.fillMaxWidth().testTag("profile.activity.expand"),
        )
        if (expanded) {
            ProfileDashboardCard(uiState)
            ProfileHistoryCard(uiState)
        }
    }
}

@Composable
private fun ProfileDashboardCard(
    uiState: com.nash.skyos.ui.viewmodel.ProfileUiState,
) {
    val user = uiState.currentUser
    val membership = user?.resolvedQuotaPlan?.rawValue?.replace('_', ' ')?.replaceFirstChar { it.uppercase() }
        ?: stringResource(R.string.profile_plan_free)
    val aiStatus = when {
        user == null -> stringResource(R.string.profile_ai_status_guest)
        !user.hasAiDataSharingConsent -> stringResource(R.string.profile_ai_status_paused)
        !user.aiSubscriptionProvider.isNullOrBlank() -> stringResource(R.string.profile_ai_status_provider_linked)
        else -> stringResource(R.string.profile_ai_status_base)
    }

    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(stringResource(R.string.profile_dashboard_title), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.profile_dashboard_subtitle),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )

            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                ProfileDashboardMetric(stringResource(R.string.profile_membership), membership, Modifier.weight(1f))
                ProfileDashboardMetric(stringResource(R.string.profile_ai), aiStatus, Modifier.weight(1f))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                ProfileDashboardMetric(stringResource(R.string.profile_gallery), "${uiState.imageCount} ${stringResource(R.string.profile_images)}", Modifier.weight(1f))
                ProfileDashboardMetric(stringResource(R.string.profile_role), profileRoleTitle(user), Modifier.weight(1f))
            }
        }
    }
}

@Composable
private fun ProfileQuickActionsCard(
    isEditing: Boolean,
    canEdit: Boolean,
    canTriggerPrimaryActions: Boolean,
    onToggleEdit: () -> Unit,
) {
    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(stringResource(R.string.profile_quick_actions_title), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.profile_quick_actions_subtitle),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )

            if (canEdit) {
                BrandActionButton(
                    text = if (isEditing) stringResource(R.string.profile_done) else stringResource(R.string.profile_edit),
                    onClick = onToggleEdit,
                    accent = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(),
                    enabled = canTriggerPrimaryActions,
                )
            }

        }
    }
}

@Composable
private fun ProfileHistoryCard(
    uiState: com.nash.skyos.ui.viewmodel.ProfileUiState,
) {
    val latest = uiState.filteredItems.maxByOrNull { it.createdAtEpochMillis }?.createdAtEpochMillis
    val latestLabel = latest?.let { formatProfileDate(it) } ?: stringResource(R.string.profile_history_none_yet)
    val memberSince = uiState.currentUser?.registrationDateEpochMillis?.let(::formatProfileDate) ?: "-"

    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
            Text(stringResource(R.string.profile_history_title), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.profile_history_subtitle),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            ProfileHistoryRow(stringResource(R.string.profile_history_latest_created), latestLabel)
            ProfileHistoryRow(stringResource(R.string.profile_history_member_since), memberSince)
            ProfileHistoryRow(
                stringResource(R.string.profile_history_current_plan),
                stringResource(R.string.profile_plan_prefix, profilePlanTitle(uiState.currentUser)),
            )
        }
    }
}

@Composable
private fun ProfileTrustCard(
    supportEmail: String,
    onSupport: () -> Unit,
    onOpenSettings: () -> Unit,
) {
    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
            Text(stringResource(R.string.profile_trust_title), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.profile_trust_subtitle),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            if (supportEmail.isNotBlank()) {
                Text(
                    supportEmail,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            BrandActionButton(
                text = stringResource(R.string.profile_support),
                onClick = onSupport,
                accent = MaterialTheme.colorScheme.primary,
                modifier = Modifier.fillMaxWidth(),
                filled = false,
            )
            BrandActionButton(
                text = stringResource(R.string.profile_privacy_account),
                onClick = onOpenSettings,
                accent = MaterialTheme.colorScheme.primary,
                modifier = Modifier.fillMaxWidth(),
                filled = false,
            )
        }
    }
}

@Composable
private fun ProfileDashboardMetric(title: String, value: String, modifier: Modifier = Modifier) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.72f))
            .padding(12.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
    ) {
        Text(title, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(value, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.SemiBold)
    }
}

@Composable
private fun ProfileHistoryRow(title: String, value: String) {
    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
        Text(title, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(value, style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.SemiBold)
    }
}

@Composable
private fun ProfileAvatar(
    imageUrl: String?,
    fallbackText: String,
    size: androidx.compose.ui.unit.Dp = 94.dp,
) {
    Box(
        modifier = Modifier
            .size(size)
            .clip(CircleShape)
            .background(MaterialTheme.colorScheme.surface)
            .background(
                Brush.linearGradient(
                    listOf(
                        MaterialTheme.colorScheme.primary.copy(alpha = 0.24f),
                        MaterialTheme.colorScheme.tertiary.copy(alpha = 0.18f),
                    ),
                ),
            ),
        contentAlignment = Alignment.Center,
    ) {
        Text(text = fallbackText.codePoints().findFirst().let { if (it.isPresent) String(Character.toChars(it.asInt)).uppercase() else "" },
            style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Black,
            color = MaterialTheme.colorScheme.onSurface)
        if (!imageUrl.isNullOrBlank()) {
            AsyncImage(
                model = imageUrl,
                contentDescription = stringResource(R.string.profile_avatar_cd),
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize(),
            )
        }
    }
}

@Composable
private fun ProfileHeroInfoPill(
    title: String,
    value: String,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.64f))
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
    ) {
        Text(
            text = value,
            fontWeight = FontWeight.Bold,
            color = androidx.compose.ui.graphics.Color.White,
        )
        Text(
            text = title,
            color = androidx.compose.ui.graphics.Color.White.copy(alpha = 0.90f),
            style = MaterialTheme.typography.labelSmall,
        )
    }
}

@Composable
private fun ProfileSocialButton(
    title: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    onClick: () -> Unit,
) {
    Surface(onClick = onClick, shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
        color = Color.Black.copy(alpha = .64f), contentColor = Color.White) {
        Row(Modifier.heightIn(min = 44.dp).padding(horizontal = 12.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Icon(icon, contentDescription = null, modifier = Modifier.size(18.dp))
            Text(title, style = MaterialTheme.typography.labelLarge)
        }
    }
}

@Composable
private fun ProfileGalleryActionButton(
    title: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    onClick: () -> Unit,
    enabled: Boolean = true,
) {
    BrandActionButton(
        text = title,
        onClick = onClick,
        accent = MaterialTheme.colorScheme.primary,
        icon = icon,
        compact = true,
        enabled = enabled,
    )
}

@Composable
private fun ProfileUploadStatusCard(
    title: String,
    detail: String,
) {
    SkydownPremiumStatePanel(title = title, body = detail, icon = Icons.Default.PermMedia, loading = true)
}

@Composable
private fun ProfileGalleryEmptyState(
    canEdit: Boolean,
) {
    SkydownPremiumStatePanel(
        title = if (canEdit) {
            stringResource(R.string.profile_gallery_empty_editable_title)
        } else {
            stringResource(R.string.profile_gallery_empty_readonly_title)
        },
        body = if (canEdit) {
            stringResource(R.string.profile_gallery_empty_editable_subtitle)
        } else {
            stringResource(R.string.profile_gallery_empty_readonly_subtitle)
        },
        icon = Icons.Default.PermMedia,
        accent = MaterialTheme.colorScheme.primary,
    )
}

@Composable
private fun GalleryTile(
    item: ProfileGalleryItem,
    modifier: Modifier = Modifier,
    canDelete: Boolean = false,
    onDelete: (() -> Unit)? = null,
    onOpen: () -> Unit,
) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val interaction = remember { MutableInteractionSource() }
    val scheme = MaterialTheme.colorScheme
    val shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius)
    Column(
        modifier = modifier
            .clip(shape)
            .background(scheme.surface)
            .skydownPressable(interactionSource = interaction, pressedScale = 0.982f)
            .clickable(interactionSource = interaction, indication = null, role = androidx.compose.ui.semantics.Role.Button, onClick = onOpen)
            .testTag("profile.gallery.item.${item.id}"),
    ) {
        Box(
            modifier = if (largeText) Modifier.fillMaxWidth().height(200.dp)
                else Modifier.fillMaxWidth().aspectRatio(1f),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Default.PermMedia, contentDescription = null,
                tint = scheme.onSurfaceVariant, modifier = Modifier.size(32.dp))
            SubcomposeAsyncImage(
                model = item.thumbnailUrl?.takeIf { it.isNotBlank() } ?: item.mediaUrl,
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize(),
                loading = { Icon(Icons.Default.PermMedia, contentDescription = "Vorschau wird geladen", modifier = Modifier.size(32.dp)) },
                error = {
                    Column(Modifier.fillMaxSize().padding(12.dp), horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Default.PermMedia, contentDescription = null)
                        Text("Vorschau nicht geladen", style = MaterialTheme.typography.bodySmall)
                        Text("Tippen zum Öffnen", style = MaterialTheme.typography.labelSmall)
                    }
                },
            )
            if (canDelete && onDelete != null) {
                SkydownPremiumIconAction(
                    icon = Icons.Default.Delete,
                    contentDescription = stringResource(R.string.common_remove),
                    onClick = onDelete,
                    modifier = Modifier.align(Alignment.TopEnd)
                        .padding(SkydownUiTokens.stackSpacingMicro)
                        .testTag("profile.gallery.delete.${item.id}"),
                    accent = scheme.error,
                    size = 48.dp,
                    iconSize = SkydownUiTokens.buttonStandardIconSize,
                    shape = CircleShape,
                )
            }
        }
        Column(
            modifier = Modifier.fillMaxWidth().padding(SkydownUiTokens.stackSpacingCompact),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
        ) {
            Text(item.title, style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold, color = scheme.onSurface,
                maxLines = if (largeText) Int.MAX_VALUE else 2)
            item.caption?.takeIf { it.isNotBlank() }?.let { caption ->
                Text(caption, style = MaterialTheme.typography.bodySmall,
                    color = scheme.onSurfaceVariant,
                    maxLines = if (largeText) Int.MAX_VALUE else 2)
            }
        }
    }
}

@Composable
private fun ProfileImageViewerDialog(
    item: ProfileGalleryItem,
    onDismiss: () -> Unit,
) {
    var loadAttempt by remember(item.id, item.mediaUrl) { mutableIntStateOf(0) }
    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .background(Color.Black)
                .safeDrawingPadding(),
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(SkydownUiTokens.cardPadding),
                verticalAlignment = Alignment.Top,
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = item.title,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color.White,
                        maxLines = 2,
                    )
                    if (!item.caption.isNullOrBlank()) {
                        Text(
                            text = item.caption.orEmpty(),
                            style = MaterialTheme.typography.bodyMedium,
                            color = Color.White.copy(alpha = 0.85f),
                            maxLines = 2,
                        )
                    }
                }

                SkydownPremiumIconAction(
                    contentDescription = stringResource(R.string.common_close),
                    onClick = onDismiss,
                    accent = Color.White,
                    icon = Icons.Default.Close,
                    modifier = Modifier.testTag("profile.gallery.viewer.close"),
                    size = 48.dp,
                    iconSize = 20.dp,
                )
            }
            Box(Modifier.fillMaxWidth().weight(1f)) {
            key(item.mediaUrl, loadAttempt) {
            SubcomposeAsyncImage(
                model = item.mediaUrl,
                contentDescription = item.title,
                modifier = Modifier
                    .fillMaxSize()
                    .padding(SkydownUiTokens.cardPadding),
                contentScale = ContentScale.Fit,
                loading = {
                    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                        SkydownPremiumStatePanel(title = "Bildvorschau wird geladen", body = "Das Originalbild wird abgerufen. Deine Galerie bleibt unverändert.", loading = true)
                    }
                },
                error = {
                    Column(
                        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(24.dp),
                        verticalArrangement = Arrangement.Center,
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        SkydownPremiumStatePanel(title = stringResource(R.string.profile_gallery_load_failed),
                            body = "Prüfe deine Verbindung. Erneut laden ruft nur die Vorschau ab und ändert deine Galerie nicht.",
                            modifier = Modifier.testTag("profile.gallery.viewer.error"), tone = SkydownFeedbackTone.Error)
                        if (item.mediaUrl.isNotBlank()) {
                            TextButton(onClick = { loadAttempt += 1 },
                                modifier = Modifier.testTag("profile.gallery.viewer.retry")) {
                                Text(stringResource(R.string.video_library_retry), color = Color.White)
                            }
                        }
                    }
                },
            )
            }
            }
        }
    }
}

private fun normalizedInstagramUri(handle: String): Uri? {
    val trimmed = handle.trim()
    if (trimmed.isBlank()) return null
    return if (trimmed.contains("instagram.com", ignoreCase = true)) {
        Uri.parse(trimmed)
    } else {
        Uri.parse("https://www.instagram.com/${trimmed.removePrefix("@")}")
    }
}

private fun normalizedWhatsAppUri(rawValue: String): Uri? {
    val trimmed = rawValue.trim()
    if (trimmed.isBlank()) return null
    if (trimmed.startsWith("http", ignoreCase = true)) {
        return Uri.parse(trimmed)
    }

    val digits = trimmed.filter(Char::isDigit)
    if (digits.isBlank()) return null
    return Uri.parse("https://wa.me/$digits")
}

private fun profileRoleTitle(user: User?): String {
    return when (user?.resolvedRole) {
        UserRole.Owner -> "Owner"
        UserRole.Admin -> "Admin"
        UserRole.Subadmin -> "Creator"
        else -> "User"
    }
}

private fun profilePlanTitle(user: User?): String {
    return when (user?.resolvedQuotaPlan) {
        UserQuotaPlan.OwnerUnlimited -> "Unlimited"
        UserQuotaPlan.InternalTeam -> "Team"
        UserQuotaPlan.Creator -> "Creator"
        UserQuotaPlan.Studio -> "Studio"
        else -> "Free"
    }
}

private fun formatProfileDate(epochMillis: Long): String {
    return runCatching {
        SimpleDateFormat("dd.MM.yyyy", Locale.getDefault()).format(Date(epochMillis))
    }.getOrDefault("-")
}
