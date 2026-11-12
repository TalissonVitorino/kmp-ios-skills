package dev.kmpskills.sample.android

import android.app.Application
import dev.kmpskills.sample.data.DriverFactory
import dev.kmpskills.sample.di.SampleGraph

class SampleApplication : Application() {
    // Held at application scope so the list survives configuration changes.
    val itemListViewModel by lazy {
        SampleGraph.itemListViewModel(DriverFactory(this), BASE_URL)
    }

    private companion object {
        const val BASE_URL = "https://sample.kmpskills.dev/api"
    }
}
