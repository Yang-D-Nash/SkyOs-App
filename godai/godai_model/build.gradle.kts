plugins { id("com.android.ai-pack") }

aiPack {
    packName.set("godai_model")
    dynamicDelivery { deliveryType.set("install-time") }
}

apply(from = rootProject.file("godai/model.gradle.kts"))
