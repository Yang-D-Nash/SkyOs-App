package com.nash.skyos.ui.model

sealed interface MerchCartAddState {
    data object Idle : MerchCartAddState
    data object Adding : MerchCartAddState
    data object Added : MerchCartAddState
    data class Failed(val message: String) : MerchCartAddState

    companion object {
        fun completed(result: Result<Unit>): MerchCartAddState = result.fold(
            onSuccess = { Added },
            onFailure = { Failed(it.message.orEmpty()) },
        )
    }
}
