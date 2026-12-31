package dev.keyless.app.data

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray

/** Everything the person can choose, kept on the phone. */
object Settings {
    private lateinit var p: SharedPreferences

    fun init(c: Context) {
        p = c.getSharedPreferences("keyless", Context.MODE_PRIVATE)
    }

    private fun list(k: String, or: List<String>): List<String> {
        val s = p.getString(k, null) ?: return or
        return JSONArray(s).let { a -> List(a.length()) { a.getString(it) } }
    }

    private fun mapList(k: String): List<Map<String, Any?>> {
        val s = p.getString(k, null) ?: return emptyList()
        return try {
            val arr = JSONArray(s)
            List(arr.length()) { i ->
                val obj = arr.getJSONObject(i)
                buildMap {
                    val keys = obj.keys()
                    while (keys.hasNext()) {
                        val key = keys.next()
                        put(key, obj.get(key))
                    }
                }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    /** Languages to listen for; with several, the spoken one is detected. Never empty. */
    val languages get() = list("languages", listOf("en")).ifEmpty { listOf("en") }
    val words get() = list("words", emptyList())
    val snippets get() = mapList("snippets")
    val notes get() = mapList("notes")
    val style get() = p.getString("style", "casual") ?: "casual"
    val aiProvider get() = p.getString("aiProvider", "offline") ?: "offline"
    val aiApiKey get() = p.getString("aiApiKey", "") ?: ""
    val aiModel get() = p.getString("aiModel", "") ?: ""
    val aiBaseUrl get() = p.getString("aiBaseUrl", "") ?: ""
    val enabled get() = p.getBoolean("enabled", true)
    val removeFillers get() = p.getBoolean("removeFillers", true)
    val smartFormatting get() = p.getBoolean("smartFormatting", true)
    val interactionSounds get() = p.getBoolean("interactionSounds", true)
    val livePreview get() = p.getBoolean("livePreview", true)
    val haptics get() = p.getBoolean("haptics", true)
    val keepHistory get() = p.getBoolean("keepHistory", true)
    val bubbleScale get() = p.getFloat("bubbleScale", 1f).coerceIn(.7f, 1.4f)
    val setupDone get() = p.getBoolean("setupDone", false)

    /** Where the bubble was dragged to: its side, and its height above the keyboard in dp. */
    var bubbleOnRight
        get() = p.getBoolean("bubbleOnRight", true)
        set(v) = p.edit().putBoolean("bubbleOnRight", v).apply()
    var bubbleLift
        get() = p.getFloat("bubbleLift", 76f)
        set(v) = p.edit().putFloat("bubbleLift", v).apply()

    fun set(key: String, value: Any?) {
        val e = p.edit()
        when (key) {
            "enabled", "removeFillers", "smartFormatting", "interactionSounds", "livePreview", "haptics", "keepHistory", "setupDone" -> e.putBoolean(key, value as Boolean)
            "bubbleScale" -> e.putFloat(key, (value as Number).toFloat())
            "style", "aiProvider", "aiApiKey", "aiModel", "aiBaseUrl" -> e.putString(key, value as String)
            "languages", "words", "snippets", "notes" -> e.putString(key, JSONArray(value as List<*>).toString())
            else -> throw IllegalArgumentException("no setting called $key")
        }
        e.apply()
        Bus.send("settings", key)
    }

    fun all() = mapOf(
        "enabled" to enabled, "removeFillers" to removeFillers, "smartFormatting" to smartFormatting,
        "interactionSounds" to interactionSounds, "livePreview" to livePreview, "haptics" to haptics,
        "keepHistory" to keepHistory, "bubbleScale" to bubbleScale.toDouble(), "setupDone" to setupDone,
        "style" to style, "aiProvider" to aiProvider, "aiApiKey" to aiApiKey, "aiModel" to aiModel, "aiBaseUrl" to aiBaseUrl,
        "languages" to languages, "words" to words, "snippets" to snippets, "notes" to notes,
    )
}
