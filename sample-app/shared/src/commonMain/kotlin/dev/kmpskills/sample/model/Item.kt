package dev.kmpskills.sample.model

import kotlinx.serialization.Serializable

@Serializable
data class Item(val id: String, val title: String, val done: Boolean)
