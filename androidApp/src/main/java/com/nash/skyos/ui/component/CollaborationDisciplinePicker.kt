package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowDropDown
import androidx.compose.material.icons.filled.Check
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.CollaborationDiscipline

@Composable
fun CollaborationDisciplinePicker(selected: CollaborationDiscipline?, onSelect: (CollaborationDiscipline?) -> Unit) {
    var open by remember { mutableStateOf(false) }
    val all = stringResource(R.string.collaboration_group_all)
    val titles = mapOf(
        CollaborationDiscipline.Artists to stringResource(R.string.collaboration_group_artists),
        CollaborationDiscipline.Djs to stringResource(R.string.collaboration_group_djs),
        CollaborationDiscipline.Dance to stringResource(R.string.collaboration_group_dance),
        CollaborationDiscipline.Crew to stringResource(R.string.collaboration_group_crew),
        CollaborationDiscipline.Other to stringResource(R.string.collaboration_group_other),
    )
    Column {
        Text(stringResource(R.string.collaboration_group_label), style = MaterialTheme.typography.labelMedium)
        Box {
            OutlinedButton(onClick = { open = true }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) {
                Text(selected?.let { titles.getValue(it) } ?: all)
                Icon(Icons.Default.ArrowDropDown, contentDescription = null)
            }
            DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
                DropdownMenuItem(text = { Text(all) },
                    leadingIcon = { if (selected == null) Icon(Icons.Default.Check, contentDescription = null) },
                    onClick = { onSelect(null); open = false })
                titles.forEach { (group, title) ->
                    DropdownMenuItem(text = { Text(title) },
                        leadingIcon = { if (selected == group) Icon(Icons.Default.Check, contentDescription = null) },
                        onClick = { onSelect(group); open = false })
                }
            }
        }
    }
}
