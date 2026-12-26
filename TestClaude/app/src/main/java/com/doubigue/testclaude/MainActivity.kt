package com.doubigue.testclaude

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class MainActivity : Activity() {
    private val compteur = Compteur()

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun forme(couleur: String, rayon: Int) = GradientDrawable().apply {
        setColor(Color.parseColor(couleur))
        cornerRadius = dp(rayon).toFloat()
    }

    private fun texte(contenu: String, taille: Float, couleur: String) = TextView(this).apply {
        text = contenu
        textSize = taille
        gravity = Gravity.CENTER
        setTextColor(Color.parseColor(couleur))
    }

    private fun bouton(libelle: String, couleur: String) = Button(this).apply {
        text = libelle
        textSize = 18f
        isAllCaps = false
        setTextColor(Color.WHITE)
        background = forme(couleur, 32)
        stateListAnimator = null
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val nombre = texte("0", 96f, "#FFFFFF").apply { typeface = Typeface.DEFAULT_BOLD }
        val carte = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = forme("#22FFFFFF", 28)
            setPadding(dp(24), dp(32), dp(24), dp(32))
            addView(nombre)
            addView(texte("clics", 18f, "#C9C6FF"))
        }
        val plus = bouton("Cliquez-moi", "#FF7A59").apply {
            setOnClickListener {
                it.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
                nombre.text = compteur.incrementer().toString()
                nombre.scaleX = 1.2f
                nombre.scaleY = 1.2f
                nombre.animate().scaleX(1f).scaleY(1f).setDuration(150).start()
            }
        }
        val zero = bouton("Remettre à zéro", "#33FFFFFF").apply {
            setOnClickListener { nombre.text = compteur.remettreAZero().toString() }
        }
        fun marge(haut: Int, hauteur: Int = LinearLayout.LayoutParams.WRAP_CONTENT) =
            LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, hauteur).apply { topMargin = dp(haut) }

        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(32), dp(32), dp(32), dp(32))
            addView(texte("Test Claude", 28f, "#FFFFFF"))
            addView(carte, marge(32))
            addView(plus, marge(32, dp(64)))
            addView(zero, marge(16, dp(56)))
        })
    }
}
