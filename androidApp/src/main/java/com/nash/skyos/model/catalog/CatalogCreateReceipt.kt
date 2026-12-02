package com.nash.skyos.model.catalog

object CatalogCreateReceipt {
    fun mayClose(submittedID: String, currentID: String, succeeded: Boolean) = succeeded && submittedID.isNotEmpty() && submittedID == currentID
}
