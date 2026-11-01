package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DatePicker
import androidx.compose.material3.DatePickerDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TimePicker
import androidx.compose.material3.rememberDatePickerState
import androidx.compose.material3.rememberTimePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.res.stringResource
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.productivity.ReminderCreationError
import java.text.DateFormat
import java.util.Calendar
import java.util.Date
import com.nash.skyos.productivity.ReminderDateSelection

/** Inputs stay local; the caller closes only after a confirmed account-bound write. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeReminderCaptureSheet(title: String, onTitle: (String) -> Unit, saving: Boolean,
    error: ReminderCreationError?, onCreate: (String, Date) -> Unit, onCancel: () -> Unit) {
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    fun endEditing() { focus.clearFocus(force = true); keyboard?.hide() }
    var dueMillis by rememberSaveable { mutableLongStateOf((System.currentTimeMillis() / 60000 + 60) * 60000) }
    var dateOpen by rememberSaveable { mutableStateOf(false) }
    var timeOpen by rememberSaveable { mutableStateOf(false) }
    val future = dueMillis > System.currentTimeMillis()
    val is24Hour = android.text.format.DateFormat.is24HourFormat(LocalContext.current)
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text(stringResource(R.string.home_quick_create_reminder), style = MaterialTheme.typography.titleLarge)
        Text(stringResource(R.string.home_reminder_form_help), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        SkydownPremiumTextField(title, onTitle, label = stringResource(R.string.home_sheet_reminder_title_hint),
            enabled = !saving, keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences, imeAction = ImeAction.Done),
            keyboardActions = KeyboardActions(onDone = { endEditing() }))
        Text(DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT).format(Date(dueMillis)),
            style = MaterialTheme.typography.bodyLarge)
        FlowDateActions(saving, { endEditing(); dateOpen = true }, { endEditing(); timeOpen = true })
        if (title.trim().length > 180) Text(stringResource(R.string.home_reminder_form_title_limit),
            color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
        if (!future) Text(stringResource(R.string.home_reminder_form_future),
            color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
        if (error == ReminderCreationError.NotConfirmed) Text(stringResource(R.string.home_reminder_form_unconfirmed),
            color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
        BrandActionButton(stringResource(R.string.home_sheet_add), {
            endEditing()
            if (title.isNotBlank() && title.trim().length <= 180 && dueMillis > System.currentTimeMillis()) onCreate(title.trim(), Date(dueMillis))
        }, MaterialTheme.colorScheme.primary, enabled = title.isNotBlank() && title.trim().length <= 180 && future, isLoading = saving,
            modifier = Modifier.fillMaxWidth())
        TextButton(onClick = { endEditing(); onCancel() }, enabled = !saving, modifier = Modifier.fillMaxWidth()) {
            Text(stringResource(R.string.common_cancel))
        }
    }
    if (dateOpen && !saving) {
        val utcDay = ReminderDateSelection.initialDay(dueMillis)
        val picker = rememberDatePickerState(initialSelectedDateMillis = utcDay)
        DatePickerDialog(onDismissRequest = { dateOpen = false }, confirmButton = {
            TextButton(onClick = {
                picker.selectedDateMillis?.let { value ->
                    dueMillis = ReminderDateSelection.applyingDay(dueMillis, value)
                }; dateOpen = false
            }, enabled = picker.selectedDateMillis != null) { Text(stringResource(android.R.string.ok)) }
        }, dismissButton = { TextButton(onClick = { dateOpen = false }) { Text(stringResource(R.string.common_cancel)) } }) {
            DatePicker(picker)
        }
    }
    if (timeOpen && !saving) {
        val local = Calendar.getInstance().apply { timeInMillis = dueMillis }
        val picker = rememberTimePickerState(local.get(Calendar.HOUR_OF_DAY), local.get(Calendar.MINUTE), is24Hour)
        AlertDialog(onDismissRequest = { timeOpen = false }, title = { Text(stringResource(R.string.home_sheet_reminder_pick_time)) },
            text = { TimePicker(picker) }, confirmButton = {
                TextButton(onClick = {
                    local.set(Calendar.HOUR_OF_DAY, picker.hour); local.set(Calendar.MINUTE, picker.minute)
                    local.set(Calendar.SECOND, 0); local.set(Calendar.MILLISECOND, 0)
                    dueMillis = local.timeInMillis; timeOpen = false
                }) { Text(stringResource(android.R.string.ok)) }
            }, dismissButton = { TextButton(onClick = { timeOpen = false }) { Text(stringResource(R.string.common_cancel)) } })
    }
}

@Composable
private fun FlowDateActions(saving: Boolean, onDate: () -> Unit, onTime: () -> Unit) {
    val largeType = androidx.compose.ui.platform.LocalDensity.current.fontScale >= 1.5f
    @Composable fun buttons(modifier: Modifier) {
        BrandActionButton(stringResource(R.string.home_sheet_reminder_pick_date), onDate, MaterialTheme.colorScheme.primary,
            modifier = modifier, filled = false, enabled = !saving)
        BrandActionButton(stringResource(R.string.home_sheet_reminder_pick_time), onTime, MaterialTheme.colorScheme.primary,
            modifier = modifier, filled = false, enabled = !saving)
    }
    if (largeType) Column(verticalArrangement = Arrangement.spacedBy(8.dp)) { buttons(Modifier.fillMaxWidth()) }
    else Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { buttons(Modifier.weight(1f)) }
}
