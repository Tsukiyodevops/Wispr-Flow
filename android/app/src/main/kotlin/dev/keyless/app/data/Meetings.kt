package dev.keyless.app.data

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/** Stores recorded multi-speaker meetings as JSON on disk. */
object Meetings {
    private lateinit var file: File

    fun init(c: Context) {
        file = File(c.filesDir, "meetings.json")
    }

    @Synchronized
    fun all(): List<Map<String, Any?>> {
        if (!file.exists()) return emptyList()
        return try {
            val arr = JSONArray(file.readText())
            List(arr.length()) { i -> arr.getJSONObject(i).toMap() }
        } catch (_: Exception) {
            emptyList()
        }
    }

    @Synchronized
    fun save(meeting: Map<String, Any?>) {
        val list = all().toMutableList()
        val id = (meeting["id"] as? Number)?.toLong() ?: System.currentTimeMillis()
        val idx = list.indexOfFirst { (it["id"] as? Number)?.toLong() == id }
        val normalized = meeting.toMutableMap().apply { put("id", id) }
        if (idx >= 0) list[idx] = normalized else list.add(0, normalized)
        write(list)
        Bus.send("meetings")
    }

    @Synchronized
    fun delete(id: Long) {
        val list = all().filterNot { (it["id"] as? Number)?.toLong() == id }
        write(list)
        Bus.send("meetings")
    }

    private fun write(list: List<Map<String, Any?>>) {
        val arr = JSONArray()
        for (item in list) arr.put(JSONObject(item))
        file.writeText(arr.toString())
    }

    private fun JSONObject.toMap(): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>()
        val keys = keys()
        while (keys.hasNext()) {
            val k = keys.next()
            map[k] = when (val v = get(k)) {
                JSONObject.NULL -> null
                is JSONObject -> v.toMap()
                is JSONArray -> v.toList()
                else -> v
            }
        }
        return map
    }

    private fun JSONArray.toList(): List<Any?> = List(length()) { i ->
        when (val v = get(i)) {
            JSONObject.NULL -> null
            is JSONObject -> v.toMap()
            is JSONArray -> v.toList()
            else -> v
        }
    }
}
