package dev.kmpskills.sample.data

import app.cash.sqldelight.db.SqlDriver

/** Creates the on-disk SQLDelight driver; Android needs a Context, iOS needs nothing. */
expect class DriverFactory {
    fun createDriver(): SqlDriver
}
