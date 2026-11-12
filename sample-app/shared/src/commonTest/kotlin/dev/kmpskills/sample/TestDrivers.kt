package dev.kmpskills.sample

import app.cash.sqldelight.db.SqlDriver

/** A fresh, schema-initialised, in-memory SQLDelight driver (JVM and iOS provide the actual). */
expect fun createInMemoryDriver(): SqlDriver
