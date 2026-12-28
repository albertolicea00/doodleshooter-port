package com.doodleshooter.apklis

/** Results sent to GDScript; native/scripts/game.gd maps them to messages. */
internal object SupportResult {
    const val PAID = "paid"
    const val ALREADY_ACTIVE = "already_active"
    const val CANCELLED = "cancelled"
    const val SIGN_IN = "sign_in"
    const val APKLIS_MISSING = "apklis_missing"
    const val OFFLINE = "offline"
    const val FAILED = "failed"
}

/**
 * The library answers "paid" both after a real payment and when the account still holds an active
 * license. Only the first one shows the payment QR, which is how the two are told apart.
 */
internal fun interpretPurchase(response: Map<String, Any>?, qrShown: Boolean): String = when {
    response == null -> SupportResult.FAILED
    response["paid"] == true -> if (qrShown) SupportResult.PAID else SupportResult.ALREADY_ACTIVE
    // Closing the QR dialog is the only failure that carries "success".
    response["success"] == false -> SupportResult.CANCELLED
    (response["status_code"] as? Number)?.toInt() in setOf(401, 403) -> SupportResult.SIGN_IN
    else -> SupportResult.FAILED
}
