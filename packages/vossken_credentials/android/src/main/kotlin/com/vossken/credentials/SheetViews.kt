package com.vossken.credentials

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.text.InputType
import android.text.method.PasswordTransformationMethod
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.inputmethod.EditorInfo
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.RadioButton
import android.widget.TextView
import androidx.annotation.ColorRes
import androidx.annotation.DrawableRes
import androidx.annotation.RequiresApi
import androidx.annotation.StringRes
import androidx.core.view.ViewCompat
import androidx.core.widget.doAfterTextChanged
import com.google.android.material.button.MaterialButton
import com.google.android.material.checkbox.MaterialCheckBox
import com.google.android.material.progressindicator.LinearProgressIndicator
import com.google.android.material.textfield.TextInputEditText
import com.google.android.material.textfield.TextInputLayout

/** The parts that the sheets are made of, in the look of the app. */
@RequiresApi(Build.VERSION_CODES.R)
internal class SheetViews(private val context: Context, private val host: CredentialsHost?) {
    private val fonts = mutableMapOf<Int, Typeface>()

    private fun font(weight: Int): Typeface = fonts.getOrPut(weight) {
        try {
            host?.font(context, weight)
        } catch (_: Exception) {
            null
        } ?: Typeface.create(Typeface.DEFAULT, weight, false)
    }

    fun dp(value: Int): Int = (value * context.resources.displayMetrics.density).toInt()

    private fun color(@ColorRes id: Int) = context.getColor(id)

    private fun tint(@ColorRes id: Int) = ColorStateList.valueOf(color(id))

    fun wide(top: Int = 0) =
        LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply { topMargin = dp(top) }

    fun column(vararg children: View): LinearLayout = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        children.forEach(::addView)
    }

    private fun text(
        value: CharSequence,
        size: Float,
        weight: Int = 400,
        @ColorRes color: Int = R.color.vossken_on_surface,
        top: Int = 0,
    ) = TextView(context).apply {
        text = value
        setTextSize(TypedValue.COMPLEX_UNIT_SP, size)
        typeface = font(weight)
        setTextColor(color(color))
        setLineSpacing(0f, 1.15f)
        layoutParams = wide(top)
    }

    fun body(value: CharSequence, top: Int = 0) =
        text(value, 14f, color = R.color.vossken_on_surface_variant, top = top)

    /** The app's name, then what the sheet is about. */
    fun header(title: String, line: String?): View = column(
        LinearLayout(context).apply {
            gravity = Gravity.CENTER_VERTICAL
            addView(
                ImageView(context).apply { setImageResource(R.drawable.vossken_logo) },
                LinearLayout.LayoutParams(dp(20), dp(24)).apply { marginEnd = dp(8) },
            )
            addView(text(context.getString(R.string.vossken_app_name), 14f, 500))
        },
        text(title, 24f, 600, top = 16).also { ViewCompat.setAccessibilityHeading(it, true) },
    ).apply {
        if (!line.isNullOrEmpty()) addView(body(line, top = 4))
        layoutParams = wide()
    }

    fun label(@StringRes value: Int): View = label(context.getString(value))

    fun label(value: String): View =
        text(value, 14f, 500, R.color.vossken_primary, top = 24)
            .also { ViewCompat.setAccessibilityHeading(it, true) }

    private fun icon(@DrawableRes id: Int, @ColorRes color: Int) = ImageView(context).apply {
        setImageResource(id)
        imageTintList = tint(color)
        importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
    }

    fun note(@DrawableRes icon: Int, @StringRes value: Int): View = LinearLayout(context).apply {
        layoutParams = wide(16)
        addView(
            icon(icon, R.color.vossken_on_surface_variant),
            LinearLayout.LayoutParams(dp(18), dp(18)).apply { marginEnd = dp(12) },
        )
        addView(
            text(context.getString(value), 12f, color = R.color.vossken_on_surface_variant),
            LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f),
        )
    }

    fun progress(): LinearProgressIndicator = LinearProgressIndicator(context).apply {
        isIndeterminate = true
        layoutParams = wide(16)
    }

    // Rows

    /** Rows with small gaps, in one rounded group. */
    fun group(rows: List<View>, top: Int = 12): LinearLayout = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        layoutParams = wide(top)
        background = GradientDrawable().apply { cornerRadius = dp(16).toFloat() }
        clipToOutline = true
        rows.forEachIndexed { index, row -> addView(row, wide(if (index == 0) 0 else 2)) }
    }

    /** The circle at the start of a row: an item's letters, or an icon. */
    fun circle(letters: String?, @DrawableRes icon: Int): View = FrameLayout(context).apply {
        background = GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(color(R.color.vossken_secondary_container))
        }
        importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS
        val content = if (letters == null) {
            icon(icon, R.color.vossken_on_secondary_container)
        } else {
            text(letters, 16f, 500, R.color.vossken_on_secondary_container).apply {
                // Keeps its size, like an icon.
                setTextSize(TypedValue.COMPLEX_UNIT_DIP, 16f)
                setLineSpacing(0f, 1f)
            }
        }
        val size = if (letters == null) dp(24) else WRAP_CONTENT
        addView(content, FrameLayout.LayoutParams(size, size, Gravity.CENTER))
    }

    /**
     * [selected] makes the row a choice; otherwise it leads somewhere. A row that
     * isn't [enabled] says why in its [line]. Without [onClick] it only shows
     * something.
     */
    fun row(
        circle: View,
        title: String,
        line: String,
        selected: Boolean? = null,
        enabled: Boolean = true,
        onClick: (() -> Unit)?,
    ): View = LinearLayout(context).apply {
        gravity = Gravity.CENTER_VERTICAL
        minimumHeight = dp(72)
        setPadding(dp(16), dp(12), dp(16), dp(12))
        val shape = GradientDrawable().apply {
            cornerRadius = dp(4).toFloat()
            setColor(color(R.color.vossken_row))
        }
        background = RippleDrawable(tint(R.color.vossken_outline_variant), shape, null)
        if (!enabled) circle.alpha = DISABLED_ALPHA
        addView(circle, LinearLayout.LayoutParams(dp(40), dp(40)))
        val name = text(title, 16f).apply { if (!enabled) alpha = DISABLED_ALPHA }
        addView(
            column(name).apply { if (line.isNotEmpty()) addView(body(line, top = 2)) },
            LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f).apply {
                marginStart = dp(16)
                marginEnd = dp(16)
            },
        )
        val end = when (selected) {
            null -> icon(R.drawable.vossken_ic_chevron_right, R.color.vossken_on_surface_variant)
            true -> icon(R.drawable.vossken_ic_radio_button_checked, R.color.vossken_primary)
            false -> icon(R.drawable.vossken_ic_radio_button_unchecked, R.color.vossken_on_surface_variant)
        }
        isEnabled = enabled
        if (enabled && onClick != null) {
            addView(end, LinearLayout.LayoutParams(dp(24), dp(24)))
            setOnClickListener { onClick() }
        }
        accessibilityDelegate = object : View.AccessibilityDelegate() {
            override fun onInitializeAccessibilityNodeInfo(
                host: View,
                info: android.view.accessibility.AccessibilityNodeInfo,
            ) {
                super.onInitializeAccessibilityNodeInfo(host, info)
                if (selected == null) return
                info.className = RadioButton::class.java.name
                info.isCheckable = true
                info.isChecked = selected
            }
        }
    }

    /** Shows a value that can't be changed here. */
    fun value(@DrawableRes icon: Int, @StringRes label: Int, value: String, spoken: String? = null): View =
        LinearLayout(context).apply {
            gravity = Gravity.CENTER_VERTICAL
            minimumHeight = dp(72)
            setPadding(dp(16), dp(12), dp(16), dp(12))
            background = GradientDrawable().apply {
                cornerRadius = dp(4).toFloat()
                setColor(color(R.color.vossken_row))
            }
            addView(
                icon(icon, R.color.vossken_primary),
                LinearLayout.LayoutParams(dp(24), dp(24)).apply { marginEnd = dp(16) },
            )
            val name = context.getString(label)
            addView(
                column(
                    text(name, 12f, 500, R.color.vossken_on_surface_variant),
                    text(value, 16f, top = 2),
                ),
                LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f),
            )
            contentDescription = "$name, ${spoken ?: value}"
        }

    fun checkbox(@StringRes value: Int, checked: Boolean): MaterialCheckBox =
        MaterialCheckBox(context).apply {
            text = context.getString(value)
            isChecked = checked
            typeface = font(400)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            setTextColor(color(R.color.vossken_on_surface))
            minimumHeight = dp(48)
            letterSpacing = 0f
            // Lines the box itself up with the text above.
            layoutParams = wide(12).apply { marginStart = -dp(7) }
        }

    /** Says in the middle of the sheet that there is nothing to choose. */
    fun empty(title: String, value: String): View = column(
        icon(R.drawable.vossken_ic_search, R.color.vossken_on_surface_variant).apply {
            layoutParams = LinearLayout.LayoutParams(dp(40), dp(40)).apply { gravity = Gravity.CENTER }
        },
        text(title, 16f, 500, top = 12).apply { gravity = Gravity.CENTER },
        body(value, top = 4).apply { gravity = Gravity.CENTER },
    ).apply { layoutParams = wide(24) }

    // Fields and buttons

    /** Nothing that is typed here is learned, suggested or filled in. */
    fun field(
        @StringRes label: Int,
        @DrawableRes icon: Int,
        secret: Boolean,
        action: Int = if (secret) EditorInfo.IME_ACTION_DONE else EditorInfo.IME_ACTION_SEARCH,
    ) =
        TextInputLayout(context, null, com.google.android.material.R.attr.textInputOutlinedStyle).apply {
            hint = context.getString(label)
            typeface = font(400)
            setStartIconDrawable(icon)
            val radius = dp(12).toFloat()
            setBoxCornerRadii(radius, radius, radius, radius)
            if (secret) endIconMode = TextInputLayout.END_ICON_PASSWORD_TOGGLE
            layoutParams = wide(24)
            val input = TextInputEditText(this.context).apply {
                // First, because it replaces what hides a password.
                isSingleLine = true
                inputType = InputType.TYPE_CLASS_TEXT or
                    if (secret) InputType.TYPE_TEXT_VARIATION_PASSWORD
                    else InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS
                imeOptions = EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING or action
                typeface = font(400)
                if (secret) transformationMethod = PasswordTransformationMethod.getInstance()
            }
            addView(input)
        }

    fun search(onChange: (String) -> Unit): TextInputLayout =
        field(R.string.vossken_search, R.drawable.vossken_ic_search, secret = false).apply {
            layoutParams = wide(16)
            editText!!.doAfterTextChanged { onChange(it.toString()) }
        }

    private fun button(style: Int, value: String, @DrawableRes icon: Int?, onClick: () -> Unit) =
        MaterialButton(context, null, style).apply {
            text = value
            typeface = font(500)
            letterSpacing = 0f
            if (icon != null) {
                setIconResource(icon)
                iconGravity = MaterialButton.ICON_GRAVITY_TEXT_START
            }
            setOnClickListener { onClick() }
        }

    fun filled(value: String, @DrawableRes icon: Int? = null, onClick: () -> Unit) =
        button(com.google.android.material.R.attr.materialButtonStyle, value, icon, onClick)

    fun outlined(value: String, @DrawableRes icon: Int? = null, onClick: () -> Unit) =
        button(com.google.android.material.R.attr.materialButtonOutlinedStyle, value, icon, onClick)

    fun plain(value: String, onClick: () -> Unit) =
        button(com.google.android.material.R.attr.borderlessButtonStyle, value, null, onClick)

    fun destructive(value: String, onClick: () -> Unit) = filled(value, onClick = onClick).apply {
        backgroundTintList = tint(R.color.vossken_error)
        setTextColor(color(R.color.vossken_on_error))
    }

    /** One or two large buttons under each other. */
    fun stacked(vararg buttons: MaterialButton): View = column().apply {
        buttons.forEachIndexed { index, button ->
            button.insetTop = 0
            button.insetBottom = 0
            button.minimumHeight = dp(56)
            button.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            addView(button, wide(if (index == 0) 0 else 8))
        }
    }

    /** Buttons at the end of the line, the main one last. */
    fun trailing(vararg buttons: MaterialButton): View = LinearLayout(context).apply {
        gravity = Gravity.END
        buttons.forEachIndexed { index, button ->
            addView(
                button,
                LinearLayout.LayoutParams(WRAP_CONTENT, WRAP_CONTENT)
                    .apply { if (index > 0) marginStart = dp(8) },
            )
        }
    }

    private companion object {
        const val DISABLED_ALPHA = 0.5f
    }
}
