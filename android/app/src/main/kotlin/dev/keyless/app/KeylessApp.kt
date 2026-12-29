package dev.keyless.app

import android.app.Application
import dev.keyless.app.data.History
import dev.keyless.app.data.Settings
import dev.keyless.app.speech.Packs
import dev.keyless.app.speech.Speech

class KeylessApp : Application() {
    override fun onCreate() {
        super.onCreate()
        Settings.init(this)
        History.init(this)
        Packs.init(this)
        Speech.init(this)
    }
}
