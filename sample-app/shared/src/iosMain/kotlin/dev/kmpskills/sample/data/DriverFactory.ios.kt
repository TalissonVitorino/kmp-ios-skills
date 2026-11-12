package dev.kmpskills.sample.data

import app.cash.sqldelight.db.SqlDriver
import app.cash.sqldelight.driver.native.NativeSqliteDriver
import dev.kmpskills.sample.SampleDatabase

actual class DriverFactory {
    actual fun createDriver(): SqlDriver = NativeSqliteDriver(SampleDatabase.Schema, "sample.db")
}
