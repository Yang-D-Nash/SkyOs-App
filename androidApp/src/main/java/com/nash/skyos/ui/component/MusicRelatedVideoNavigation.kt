package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.model.MusicRelatedVideoWindow
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Local window navigation only; never selection, playback, data reload or provider handoff. */
@Composable
internal fun MusicRelatedVideoNavigation(total: Int, selectedIndex: Int?, window: MusicRelatedVideoWindow,
    onChange: (MusicRelatedVideoWindow) -> Unit) {
    Column {
        SkydownPageControls(window.currentPage(total), window.pageCount(total),
            onPageChange = { onChange(window.move(it, total)) }, modifier = Modifier.testTag("music.related.pages"))
        if (selectedIndex != null && selectedIndex in 0 until total && selectedIndex !in window.visibleRange(total)) {
            TextButton(onClick = { onChange(window.enter(total, selectedIndex)) },
                modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget)
                    .testTag("music.related.show_selected")) {
                Text(stringResource(R.string.music_related_show_selected), style = SkydownBodyCaptionTextStyle)
            }
        }
    }
}
