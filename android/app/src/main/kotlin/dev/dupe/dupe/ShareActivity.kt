package dev.dupe.dupe

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Target of "Partager" (a page of a reading site, PLAN_V6 phase 49).
 * Opened inside the sharing app's task, it only hands the text over to
 * MainActivity in Dupe's own task (one Flutter engine), then closes.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val shared = intent
        if (shared?.action == Intent.ACTION_SEND) {
            startActivity(
                Intent(this, MainActivity::class.java).apply {
                    action = MainActivity.ACTION_SHARED
                    putExtra(Intent.EXTRA_TEXT, shared.getStringExtra(Intent.EXTRA_TEXT))
                    putExtra(Intent.EXTRA_SUBJECT, shared.getStringExtra(Intent.EXTRA_SUBJECT))
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                },
            )
        }
        finish()
    }
}
