package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth

internal data class ProductionPackageAccount(val uid: String, val verified: Boolean)

internal class ProductionPackageSession(private val auth: FirebaseAuth = FirebaseAuth.getInstance()) {
    val current: ProductionPackageAccount?
        get() = auth.currentUser?.let { ProductionPackageAccount(it.uid, it.isEmailVerified) }

    fun observe(onChange: (String?) -> Unit): () -> Unit {
        val listener = FirebaseAuth.AuthStateListener { onChange(it.currentUser?.uid) }
        auth.addAuthStateListener(listener)
        return { auth.removeAuthStateListener(listener) }
    }
}
