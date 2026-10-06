package com.example.pakistanone

import android.app.job.JobParameters
import android.app.job.JobService
import java.util.concurrent.Executors

class JamaatRefreshJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        executor.execute {
            try { JamaatReminderManager.refresh(this); JamaatReminderManager.rearm(this) }
            finally { jobFinished(params, false) }
        }
        return true
    }
    override fun onStopJob(params: JobParameters) = true
    companion object { private val executor = JamaatReminderManager.executor }
}
