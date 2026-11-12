package dev.kmpskills.sample.di

import dev.kmpskills.sample.SampleDatabase
import dev.kmpskills.sample.data.DriverFactory
import dev.kmpskills.sample.data.ItemRepositoryImpl
import dev.kmpskills.sample.data.KtorItemApi
import dev.kmpskills.sample.ui.ItemListViewModel
import io.ktor.client.HttpClient
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.serialization.kotlinx.json.json

/**
 * Manual wiring shared by both apps. Ktor and SQLDelight stay `implementation` dependencies of
 * `:shared`, so the native apps get a ready view model instead of assembling the graph themselves.
 */
object SampleGraph {
    fun itemListViewModel(driverFactory: DriverFactory, baseUrl: String): ItemListViewModel {
        val client = HttpClient { install(ContentNegotiation) { json() } }
        val database = SampleDatabase(driverFactory.createDriver())
        return ItemListViewModel(ItemRepositoryImpl(KtorItemApi(client, baseUrl), database))
    }
}
