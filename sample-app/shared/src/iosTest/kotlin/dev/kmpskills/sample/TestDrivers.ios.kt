package dev.kmpskills.sample

import app.cash.sqldelight.db.SqlDriver
import app.cash.sqldelight.driver.native.inMemoryDriver

// inMemoryDriver pins a single connection; a plain ":memory:" name would give each pooled
// connection its own empty database.
actual fun createInMemoryDriver(): SqlDriver = inMemoryDriver(SampleDatabase.Schema)
