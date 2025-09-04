package com.trivus.trivus_app

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)  // ★ 새 딥링크 인텐트를 Activity에 세팅 (중요)
    }
}