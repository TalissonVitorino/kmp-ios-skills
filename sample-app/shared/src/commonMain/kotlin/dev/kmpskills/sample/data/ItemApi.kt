package dev.kmpskills.sample.data

import dev.kmpskills.sample.model.Item
import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.get

interface ItemApi {
    suspend fun fetchItems(): List<Item>
}

class KtorItemApi(
    private val client: HttpClient,
    private val baseUrl: String,
) : ItemApi {
    override suspend fun fetchItems(): List<Item> =
        client.get("$baseUrl/items").body()
}
