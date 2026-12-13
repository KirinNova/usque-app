package io.github.kirinnova.aetherlink

import android.app.Application

class UsqueApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        UiProcessReclaimer.install(this)
    }
}
