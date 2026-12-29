package com.yours.aura_wallpaper

import android.graphics.Color
import android.os.Handler
import android.os.HandlerThread
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder

/**
 * Standard Android WallpaperService so system wallpaper pickers
 * (including Samsung One UI) list Aura Wallpaper as a selectable live wallpaper.
 */
class AuraWallpaperService : WallpaperService() {
    override fun onCreateEngine(): Engine = AuraWallpaperEngine()

    private inner class AuraWallpaperEngine : Engine() {
        private var renderThread: HandlerThread? = null
        private var renderHandler: Handler? = null
        private var visible = false

        private val drawRunnable = object : Runnable {
            override fun run() {
                drawFrame()
                if (visible) {
                    renderHandler?.postDelayed(this, 1000L)
                }
            }
        }

        override fun onCreate(surfaceHolder: SurfaceHolder) {
            super.onCreate(surfaceHolder)
            renderThread = HandlerThread("AuraWallpaperRenderThread").also {
                it.start()
                renderHandler = Handler(it.looper)
            }
        }

        override fun onVisibilityChanged(visible: Boolean) {
            this.visible = visible
            if (visible) {
                renderHandler?.post(drawRunnable)
            } else {
                renderHandler?.removeCallbacks(drawRunnable)
            }
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            super.onSurfaceDestroyed(holder)
            visible = false
            renderHandler?.removeCallbacks(drawRunnable)
        }

        override fun onDestroy() {
            visible = false
            renderHandler?.removeCallbacks(drawRunnable)
            renderThread?.quitSafely()
            renderThread = null
            renderHandler = null
            super.onDestroy()
        }

        private fun drawFrame() {
            val holder = surfaceHolder ?: return
            val canvas = try {
                holder.lockCanvas()
            } catch (_: IllegalArgumentException) {
                null
            } ?: return

            try {
                canvas.drawColor(Color.parseColor("#0F172A"))
            } finally {
                holder.unlockCanvasAndPost(canvas)
            }
        }
    }
}
