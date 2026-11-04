package com.nash.skyos.data

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import org.json.JSONObject
import org.json.JSONArray
import java.io.File
import java.security.KeyStore
import java.security.MessageDigest
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

data class CheckoutPendingRecord(val requestId: String, val orderId: String? = null, val sessionId: String? = null,
    val selection: List<CheckoutSelection> = emptyList())

/** Minimal encrypted reference, never a payment receipt. Excluded from Android backup. */
object CheckoutPendingStore {
    private lateinit var directory: File
    private const val alias = "skyos.checkout.pending.v1"
    fun initialize(context: Context) { directory = File(context.noBackupFilesDir, "checkout-pending").apply { mkdirs() } }
    private fun file(uid: String): AtomicFile {
        check(::directory.isInitialized) { "Checkout-Sicherung nicht verfügbar." }
        val hash = MessageDigest.getInstance("SHA-256").digest(uid.toByteArray()).joinToString("") { "%02x".format(it) }
        return AtomicFile(File(directory, "$hash.bin"))
    }
    private fun key(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(alias, null) as? SecretKey)?.let { return it }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").apply {
            init(KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build())
        }.generateKey()
    }
    private fun read(uid: String): JSONObject? {
        val target = file(uid)
        if (!target.baseFile.exists() && !File(target.baseFile.path + ".bak").exists()) return null
        val bytes = target.readFully()
        require(bytes.size in 29..262144) { "Checkout-Sicherung beschädigt; bitte Bestellung prüfen." }
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, bytes.copyOfRange(0, 12)))
        cipher.updateAAD(uid.toByteArray())
        val json = JSONObject(String(cipher.doFinal(bytes.copyOfRange(12, bytes.size)), Charsets.UTF_8))
        require(json.getInt("schema") == 1)
        return json
    }
    @Synchronized fun load(uid: String): CheckoutPendingRecord? {
        val json = read(uid) ?: return null
        val request = json.getString("request")
        java.util.UUID.fromString(request)
        if (!json.has("selection")) json.put("selection", JSONArray()) // Older reference-only records.
        return CheckoutPendingRecord(request, json.optString("order").takeIf(String::isNotBlank),
            json.optString("session").takeIf(String::isNotBlank), decodeSelection(json))
    }
    private fun decodeSelection(json: JSONObject): List<CheckoutSelection> {
        val lines = json.getJSONArray("selection")
        require(lines.length() <= 100)
        val selection = (0 until lines.length()).map { index ->
            val line = lines.getJSONObject(index)
            CheckoutSelection(line.getString("product"), line.getString("variant"), line.getString("size"),
                line.optString("color").takeIf(String::isNotBlank), line.getInt("quantity")).also { it.validate() }
        }
        return selection
    }
    @Synchronized fun save(uid: String, record: CheckoutPendingRecord) {
        java.util.UUID.fromString(record.requestId)
        val selection = encodeSelection(record.selection)
        val json = JSONObject().put("schema", 1).put("request", record.requestId)
            .put("order", record.orderId.orEmpty()).put("session", record.sessionId.orEmpty())
            .put("selection", selection)
        write(uid, json)
    }
    @Synchronized fun loadCart(scope: String): List<CheckoutSelection>? = read("cart-v1/$scope")?.let(::decodeSelection)
    @Synchronized fun saveCart(scope: String, lines: List<CheckoutSelection>) {
        write("cart-v1/$scope", JSONObject().put("schema", 1).put("selection", encodeSelection(lines)))
    }
    @Synchronized fun saveContact(uid: String, draft: CartContactDraft) {
        draft.validate()
        write("contact-v1/$uid", JSONObject().put("schema", 1).put("name", draft.name).put("email", draft.email)
            .put("whatsApp", draft.whatsApp).put("street", draft.street).put("extra", draft.extra)
            .put("postalCode", draft.postalCode).put("city", draft.city).put("country", draft.country))
    }
    @Synchronized fun loadContact(uid: String): CartContactDraft? {
        val data = read("contact-v1/$uid") ?: return null
        return CartContactDraft(data.getString("name"), data.getString("email"), data.getString("whatsApp"),
            data.getString("street"), data.getString("extra"), data.getString("postalCode"),
            data.getString("city"), data.getString("country")).also { it.validate() }
    }
    @Synchronized fun removeContact(uid: String) { file("contact-v1/$uid").delete() }
    @Synchronized fun reserveDirectOrder(uid: String, payload: String): com.nash.skyos.model.catalog.DirectOrderIntent {
        return directJournal().reserve(uid, payload)
    }
    @Synchronized fun validateDirectOrderReceipt(intent: com.nash.skyos.model.catalog.DirectOrderIntent, orderId: String) {
        directJournal().validateReceipt(intent, orderId, expectedDirectOrderID(intent.owner, intent.requestID))
    }
    private fun directJournal(): com.nash.skyos.model.catalog.DirectOrderJournal {
        val adapter = object : com.nash.skyos.model.catalog.DirectOrderJournalPersistence {
            override fun load(owner: String): com.nash.skyos.model.catalog.DirectOrderIntent? =
                read("direct-v1/$owner")?.let {
                    com.nash.skyos.model.catalog.DirectOrderIntent(it.getString("owner"), it.getString("request"), it.getString("payload"))
                }
            override fun save(intent: com.nash.skyos.model.catalog.DirectOrderIntent) {
                val data = JSONObject().put("schema", 1).put("owner", intent.owner)
                    .put("request", intent.requestID).put("payload", intent.payload)
                require(data.toString().toByteArray().size <= 262000)
                write("direct-v1/${intent.owner}", data)
            }
            override fun remove(owner: String) { removeDeletedDirectOrder(owner) }
        }
        return com.nash.skyos.model.catalog.DirectOrderJournal(adapter)
    }
    @Synchronized fun removeDeletedDirectOrder(uid: String) {
        val target = file("direct-v1/$uid")
        target.delete()
        check(!target.baseFile.exists() && !File(target.baseFile.path + ".bak").exists()) { "Lokale Bestellsicherung konnte nicht gelöscht werden." }
    }
    @Synchronized fun loadDirectOrder(uid: String): com.nash.skyos.model.catalog.DirectOrderIntent? {
        val record = read("direct-v1/$uid") ?: return null
        check(record.getString("owner") == uid)
        return com.nash.skyos.model.catalog.DirectOrderIntent(uid,
            java.util.UUID.fromString(record.getString("request")).toString(), record.getString("payload"))
    }
    @Synchronized fun completeDirectOrder(uid: String, orderId: String) {
        val record = read("direct-v1/$uid") ?: error("Bestellsicherung fehlt.")
        check(record.getString("owner") == uid)
        val requestId = java.util.UUID.fromString(record.getString("request")).toString()
        val expected = expectedDirectOrderID(uid, requestId)
        check(orderId == expected) { "Bestellquittung passt nicht zum gesicherten Vorgang." }
        removeDeletedDirectOrder(uid)
    }
    fun expectedDirectOrderID(uid: String, requestId: String): String {
        val identity = JSONArray().put(uid).put(java.util.UUID.fromString(requestId).toString()).toString().replace("\\/", "/")
        return "direct_" + MessageDigest.getInstance("SHA-256").digest(identity.toByteArray(Charsets.UTF_8))
            .joinToString("") { "%02x".format(it) }
    }
    private fun encodeSelection(lines: List<CheckoutSelection>): JSONArray {
        require(lines.size <= 100)
        val selection = JSONArray()
        lines.forEach { line ->
            line.validate()
            selection.put(JSONObject().put("product", line.productId).put("variant", line.variantId)
                .put("size", line.size).put("color", line.color.orEmpty()).put("quantity", line.quantity))
        }
        return selection
    }
    private fun write(uid: String, json: JSONObject) {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, key()); cipher.updateAAD(uid.toByteArray())
        val target = file(uid)
        val stream = target.startWrite()
        try { stream.write(cipher.iv + cipher.doFinal(json.toString().toByteArray())); target.finishWrite(stream) }
        catch (error: Exception) { target.failWrite(stream); throw error }
    }
    @Synchronized fun remove(uid: String) { file(uid).delete() }
}
