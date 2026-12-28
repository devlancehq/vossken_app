package com.vossken.scan

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View

/** Darkens everything around the viewfinder and draws its corners. */
internal class FinderShade(context: Context) : View(context) {
    private val density = resources.displayMetrics.density
    private val frame = RectF()
    private val dim = Paint().apply { color = Color.argb(140, 0, 0, 0) }
    private val outside = Path().apply { fillType = Path.FillType.EVEN_ODD }
    private val corners = Path()
    private val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = ACCENT
        style = Paint.Style.STROKE
        strokeWidth = 5 * density
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }

    init {
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_NO
    }

    /** Leaves out the place where [finder] is. */
    fun show(finder: View) {
        val at = IntArray(2)
        val own = IntArray(2)
        finder.getLocationInWindow(at)
        getLocationInWindow(own)
        val left = (at[0] - own[0]).toFloat()
        val top = (at[1] - own[1]).toFloat()
        frame.set(left, top, left + finder.width, top + finder.height)
        outside.reset()
        outside.addRect(0f, 0f, width.toFloat(), height.toFloat(), Path.Direction.CW)
        outside.addRect(frame, Path.Direction.CW)
        corners.reset()
        val inset = stroke.strokeWidth / 2
        val leg = 36 * density
        for (x in listOf(frame.left + inset to leg, frame.right - inset to -leg)) {
            for (y in listOf(frame.top + inset to leg, frame.bottom - inset to -leg)) {
                corners.moveTo(x.first, y.first + y.second)
                corners.lineTo(x.first, y.first)
                corners.lineTo(x.first + x.second, y.first)
            }
        }
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        canvas.drawPath(outside, dim)
        canvas.drawPath(corners, stroke)
    }

    companion object {
        val ACCENT = Color.rgb(0xFF, 0xB5, 0x94)
    }
}
