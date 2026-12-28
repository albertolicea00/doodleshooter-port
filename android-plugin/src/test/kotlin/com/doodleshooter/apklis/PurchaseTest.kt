package com.doodleshooter.apklis

import org.junit.Assert.assertEquals
import org.junit.Test

class PurchaseTest {
    @Test
    fun paymentCountsOnlyWhenTheQrWasShown() {
        val paid = mapOf<String, Any>("success" to true, "paid" to true, "license" to "x")
        assertEquals(SupportResult.PAID, interpretPurchase(paid, qrShown = true))
        assertEquals(SupportResult.ALREADY_ACTIVE, interpretPurchase(paid, qrShown = false))
    }

    @Test
    fun failuresAreNeverReportedAsPaid() {
        val closed = mapOf<String, Any>("success" to false, "paid" to false, "error" to "closed")
        assertEquals(SupportResult.CANCELLED, interpretPurchase(closed, qrShown = true))
        assertEquals(SupportResult.SIGN_IN, interpretPurchase(mapOf("error" to "x", "status_code" to 401), false))
        assertEquals(SupportResult.FAILED, interpretPurchase(mapOf("error" to "x", "status_code" to 404), false))
        assertEquals(SupportResult.FAILED, interpretPurchase(null, qrShown = true))
    }
}
