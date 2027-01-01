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

import android.content.Context
import java.io.File

/** Copies of the shared files, on their way to Dart. */
object SharedFiles {
    private val pending = mutableListOf<String>()

    fun directory(context: Context) = File(context.cacheDir, "shared")

    @Synchronized
    fun add(paths: List<String>) {
        pending.addAll(paths)
    }

    @Synchronized
    fun take(): List<String> = pending.toList().also { pending.clear() }

    /** Deletes the copies, unless some are still waiting to be taken. */
    @Synchronized
    fun deleteOld(context: Context) {
        if (pending.isEmpty()) directory(context).deleteRecursively()
    }
}
