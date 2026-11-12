package dev.kmpskills.sample

import dev.kmpskills.sample.data.ItemApi
import dev.kmpskills.sample.model.Item

class FakeItemApi(var result: Result<List<Item>> = Result.success(emptyList())) : ItemApi {
    var calls = 0
        private set

    override suspend fun fetchItems(): List<Item> {
        calls++
        return result.getOrThrow()
    }
}
