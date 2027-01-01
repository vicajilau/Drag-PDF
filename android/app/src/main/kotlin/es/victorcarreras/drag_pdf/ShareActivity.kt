/*
Copyright 2022-2027 Victor Carreras

This file is part of Drag-PDF.

Drag-PDF is free software: you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any
later version.

Drag-PDF is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied
warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR
PURPOSE. See the GNU Lesser General Public License for more
details.

You should have received a copy of the GNU Lesser General
Public License along with Drag-PDF. If not, see
<https://www.gnu.org/licenses/>.
*/
package es.victorcarreras.drag_pdf

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import android.util.Log
import android.webkit.MimeTypeMap
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

/**
 * Invisible screen that receives the files that other apps share with this one.
 *
 * Some apps ask Android to empty the task before opening the one they share
 * with. As this activity has its own task, what [MainActivity] shows is kept.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val fromHistory =
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        // A file URI could point to the private files of this app.
        val contents = sharedUris().filter { it.scheme == "content" }
        if (fromHistory || contents.isEmpty()) {
            openApp()
            return
        }
        // The files can only be read while this activity exists.
        thread {
            SharedFiles.add(contents.mapNotNull(::copy))
            runOnUiThread { openApp() }
        }
    }

    private fun openApp() {
        startActivity(
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
        finish()
    }

    @Suppress("DEPRECATION")
    private fun sharedUris(): List<Uri> = when (intent.action) {
        Intent.ACTION_SEND ->
            listOfNotNull(intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))
        Intent.ACTION_SEND_MULTIPLE ->
            intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM).orEmpty()
        else -> emptyList()
    }

    /** Copies the file behind [uri], which can only be read for a while. */
    private fun copy(uri: Uri): String? = try {
        val directory = File(SharedFiles.directory(this), UUID.randomUUID().toString())
        directory.mkdirs()
        val file = File(directory, fileName(uri))
        contentResolver.openInputStream(uri)?.use { input ->
            file.outputStream().use { input.copyTo(it) }
            file.path
        }
    } catch (e: Exception) {
        Log.w("DragPDF", "Could not read a shared file", e)
        null
    }

    private fun fileName(uri: Uri): String {
        val displayName = contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        // The name comes from another app: keep only its last segment.
        val name = displayName?.let { File(it).name }
            ?.takeUnless { it.isBlank() || it == "." || it == ".." }
            ?: "shared"
        if (name.contains('.')) return name
        val extension = MimeTypeMap.getSingleton()
            .getExtensionFromMimeType(contentResolver.getType(uri))
        return if (extension == null) name else "$name.$extension"
    }
}
