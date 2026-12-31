package dev.keyless.app.speech

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import dev.keyless.app.data.Bus
import dev.keyless.app.data.Settings

/**
 * Captures live microphone audio inside the app for multi-speaker meeting notes,
 * turning speech into text segments via the on-device Speech engine.
 */
object MeetingRecorder {
    private val main = Handler(Looper.getMainLooper())
    private var recorder: Recorder? = null
    private var take: Speech.Take? = null
    private var active = false
    private var startedAt = 0L
    private var segmentStartSec = 0
    private var lastLevelAt = 0L

    private val pauseCheck = object : Runnable {
        override fun run() {
            if (!active) return
            // Commit a segment after a natural speech pause so multi-speaker turns stay separated.
            val now = SystemClock.elapsedRealtime()
            if (now - lastLevelAt > 1800 && take != null && (take?.shown?.isNotBlank() == true)) {
                flushSegment(restart = true)
            }
            main.postDelayed(this, 400)
        }
    }

    fun start(c: Context): Boolean {
        if (active) return true
        if (c.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            return false
        }
        startedAt = SystemClock.elapsedRealtime()
        segmentStartSec = 0
        lastLevelAt = startedAt
        active = true
        beginTake(c)
        main.postDelayed(pauseCheck, 400)
        return true
    }

    private fun beginTake(c: Context) {
        val t = Speech.Take(Settings.words) { preview ->
            if (active) Bus.send("meetingPreview", preview)
        }
        val r = Recorder(
            c,
            onAudio = { Speech.feed(t, it) },
            onLevel = { level ->
                if (level > 0.04f) lastLevelAt = SystemClock.elapsedRealtime()
                Bus.send("meetingLevel", level.toDouble())
            },
            onSilenced = { silenced ->
                if (silenced) Bus.send("meetingPreview", "Another app is using the microphone")
            },
            onError = { stop() },
        )
        if (!r.start()) {
            active = false
            return
        }
        Speech.begin(t)
        take = t
        recorder = r
    }

    fun flushSegment(restart: Boolean) {
        val t = take ?: return
        val r = recorder
        take = null
        recorder = null
        r?.stop()
        val ts = segmentStartSec
        segmentStartSec = ((SystemClock.elapsedRealtime() - startedAt) / 1000L).toInt()
        Speech.end(t) { res ->
            val cleaned = if (res != null) Polish.clean(res.text, res.lang, Settings.removeFillers) else ""
            if (cleaned.isNotBlank()) {
                Bus.send("meetingSegment", mapOf("text" to cleaned, "timestampSec" to ts))
            }
            Bus.send("meetingPreview", "")
        }
        if (restart && active) {
            // Re-open recorder for the next speaker turn.
            val ctx = rContext ?: return
            beginTake(ctx)
        }
    }

    private var rContext: Context? = null

    fun startWithContext(c: Context): Boolean {
        rContext = c.applicationContext
        return start(c)
    }

    fun stop() {
        if (!active) return
        active = false
        main.removeCallbacks(pauseCheck)
        flushSegment(restart = false)
        Bus.send("meetingStopped")
    }
}
